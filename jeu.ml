open Util
open Monstres

(* Tirer un monstre aléatoire *)
let random_monster () =
  if (!floor mod 5) = 0 && !floor > 0 then
    begin
      monster_is_boss := true;
      let index = Random.int (List.length all_bosses) in
      List.nth all_bosses index
    end
  else
    begin
      monster_is_boss := false;
      let index = Random.int (List.length all_monsters) in
      List.nth all_monsters index
    end

(* Initialiser un monstre aléatoire *)
let set_monster () =
  current_monster := random_monster ();
  monster_attack_stat := !current_monster.degats;
  monster_hp := int_of_float (float_of_int !current_monster.vie *. (1. +. float_of_int !bosses_killed_count/.5.));
  max_echanges := !current_monster.max_coups;
  echanges_left := !max_echanges;
  print_endline ("Un" ^ " " ^ !current_monster.name ^ " est apparu!")

(* Attaque du monstre *)
let monster_attack () =
  let modifier = 1. +. float_of_int !bosses_killed_count/.2. in
  !current_monster.attaque modifier;
  echanges_left := !echanges_left - 1;
  player_hp := !player_hp - int_of_float !monster_attack_damage


(*Genere le terrain de jeu*)
let generate_terrain () =
  print_endline ("Génération du terrain...");
  for i = 0 to terrain_size - 1 do
    for j = 0 to terrain_size - 1 do
      terrain.(i).(j) <- 
        match Random.int 4 with
        | 0 -> Red
        | 1 -> Blue
        | 2 -> Green
        | _ -> Yellow
    done;
  done

(* Échanger deux éléments voisins dans la grille *)
let swap_elements (x1, y1) (x2, y2) =
  let temp = terrain.(x1).(y1) in
  terrain.(x1).(y1) <- terrain.(x2).(y2);
  terrain.(x2).(y2) <- temp

(* Fonction pour vérifier les correspondances (horizontalement et verticalement) *)
let check_alignements () =
  let alignements = ref [] in

  (* Vérification horizontale *)
  for i = 0 to terrain_size - 1 do
    let j = ref 0 in
    while !j < terrain_size do
      let color = terrain.(i).(!j) in
      let length = ref 1 in
      while !j + !length < terrain_size && terrain.(i).(!j + !length) = color do
        incr length
      done;
      if !length >= 3 then
        alignements := (i, !j, 0, !length) :: !alignements;
      j := !j + !length
    done;
  done;

  (* Vérification verticale *)
  for j = 0 to terrain_size - 1 do
    let i = ref 0 in
    while !i < terrain_size do
      let color = terrain.(!i).(j) in
      let length = ref 1 in
      while !i + !length < terrain_size && terrain.(!i + !length).(j) = color do
        incr length
      done;
      if !length >= 3 then
        alignements := (!i, j, 1, !length) :: !alignements;
      i := !i + !length
    done;
  done;

  !alignements


(* Fonction pour supprimer les éléments correspondants et faire descendre les autres *)
let remove_alignements alignements =
  let multi =
    List.map (fun (i, j, _, length) ->
      let color = terrain.(i).(j) in 
      (length, color)
    ) alignements in
  
  (* Supprimer les correspondances (les remplacer par Vide) 
  K est la variable pour savoir la longueur de l'alignement a supprimer*)
  List.iter (fun (i, j, dir, length) ->
    if dir = 0 then
      (* Horizontalement *)
      for k = 0 to length - 1 do
        terrain.(i).(j + k) <- N
      done
    else
      (* Verticalement *)
      for k = 0 to length - 1 do
        terrain.(i + k).(j) <- N
      done
  ) alignements;

  (* Faire tomber les éléments : descente *)
  for j = terrain_size-1 downto 0 do

    (* Remplir les cases vides avec des éléments venant du haut *)
    for i = terrain_size - 1 downto 1 do
      (*si la case est vide*)
      if terrain.(i).(j) = N then 
        (*on regarde l'élément d'en haut'*)
        let t = ref (i-1) in 
        while !t > -1 do
          if terrain.(!t).(j) <> N then 
            begin
              terrain.(i).(j) <- terrain.(!t).(j);
              terrain.(!t).(j) <- N;
              t := -1
            end
          else t := !t-1
        done;
    done;

    (* On remplis les cases vides par de nouveau élément aléatoirement*)
    for i = terrain_size - 1 downto 0 do
      if terrain.(i).(j) = N then
        terrain.(i).(j) <- random_couleur();
    done;
  done;
  multi

(* Fonction pour afficher les alignements trouvées *)
let print_alignements alignements =
  List.iter (fun (i, j, dir, length) ->
    Printf.printf "Match trouvé à (%d, %d) dans la direction %d avec longueur %d\n" i j dir length
  ) alignements

(* Fonction pour appliquer les dégâts en fonction des couleurs *)
let rec degats multi combo =
  match multi with
    | [] -> ()
    | (length, color) :: reste ->
      let mult_length = float_of_int length *. 0.1 in
      let mult_length = mult_length +. 1.0 in
      let mult_combo = float_of_int combo *. 0.05 in
      let mult_combo = mult_combo +. 1.0 in
      let multiplicateur = mult_length +. mult_combo in
      begin
        match color with
        | Red -> player_hp := min !player_max_hp (!player_hp + int_of_float (mult_length *. !red))
        | Blue -> monster_hp := !monster_hp - int_of_float (multiplicateur *. !blue);
          player_attack_damage := !player_attack_damage + int_of_float (multiplicateur *. !blue);
        | Green -> monster_hp := !monster_hp - int_of_float (multiplicateur *. !green);
          player_attack_damage := !player_attack_damage + int_of_float (multiplicateur *. !green);
        | Yellow -> monster_hp := !monster_hp - int_of_float (multiplicateur *. !yellow);
          player_attack_damage := !player_attack_damage + int_of_float (multiplicateur *. !yellow);
        | Obstacle -> ()
        | N -> () (* Ne devrait pas arriver *)
      end;
      degats reste combo

(* Affiche le terrain dans le terminal *)
let affiche_terrain_terminal () =
  for i = 0 to terrain_size - 1 do
    for j = 0 to terrain_size - 1 do
      print_string (string_of_color terrain.(i).(j) ^ "  ");
    done;
    print_newline ();
  done

(* Reset la partie, utilisé après un game over *)
let reset () =
  player_max_hp := 100;
  player_hp := !player_max_hp;
  monster_hp := 100;
  echange_count := 0;
  bosses_killed_count := 0;
  floor := 1;
  game_over := false;
  monster_attack_damage := 0.0;
  player_attack_damage := 0;
  monster_attack_text := "";
  red := 5.0;
  blue := 5.0;
  green := 5.0;
  yellow := 5.0;
  generate_terrain ();
  set_monster ();
  let alignements = ref (check_alignements ()) in
  while !alignements <> [] do
    ignore(remove_alignements !alignements);
    alignements := check_alignements ();
  done

(* Vérifier si les coordonnées sont valides et échanger les éléments *)
let check_loop x1 y1 x2 y2 =
  if (abs (x1 - x2) = 1 && y1 = y2) || (abs (y1 - y2) = 1 && x1 = x2) then
    begin
      swap_elements (x1, y1) (x2, y2);
      (* Vérifier les correspondances après l'échange *)
      let stop = ref 0 in
      let combo = ref 0 in
      player_attack_damage := 0;
      while !stop >= 0 do
        print_endline "loop";
        let alignements = check_alignements () in
        if alignements <> [] then
          begin
            combo := !combo + List.length alignements;
            print_alignements alignements;
            affiche_terrain_terminal ();
            let multi = remove_alignements alignements in
            degats multi !combo;
            stop := 1;
          end
        else
          begin
            if !stop = 0 then
              begin
                swap_elements (x1, y1) (x2, y2);
                print_endline "Il n'y a pas de de match";
              end
            else
              begin
                echange_count := !echange_count + 1;
                print_endline "Fin des matchs";
                print_endline ("Combo: " ^ string_of_int !combo);
                if !monster_hp > 0 then
                  begin
                    monster_attack ();
                    if !player_hp <= 0 then
                      begin
                        print_endline "Vous n'avez plus de vie. Vous avez perdu!";
                        game_over := true;
                      end
                    else 
                      begin
                        if !echanges_left == 0 then
                          begin
                            print_endline "Vous n'avez plus de coups restants. Vous avez perdu!";
                            game_over := true;
                          end
                      end;
                  end;
                if !monster_hp <= 0 then
                  begin (* génération d'un nouveau monstre et d'un nouveau terrain *)
                    print_endline (!current_monster.name ^ " a été vaincu!");
                    floor := !floor + 1;
                    if !monster_is_boss then
                      begin
                        bosses_killed_count := !bosses_killed_count + 1;
                        go_upgrade := true;
                      end;
                    monster_attack_damage := 0.0;
                    echange_count := 0;
                    generate_terrain ();
                    let alignements_2 = ref (check_alignements ()) in
                    while !alignements_2 <> [] do
                      ignore(remove_alignements !alignements_2);
                      alignements_2 := check_alignements ();
                    done;
                    set_monster ();
                  end;
              end;
            stop := -1;
          end;
      done;
    end
  else
    begin
      print_endline "Ne peux pas s'échanger!";
    end