open Util

let bob_omb = { 
  name = "Bob-Omb";
  image = "pictures/bob-omb.png";
  vie = 40;
  degats = 50.;
  max_coups = 5;
  attaque = (fun modifier ->
    if !echanges_left == 1 then
      begin
        monster_attack_text := "Bob-Omb explose!";
        monster_attack_damage := !monster_attack_stat *. modifier;
        echanges_left := !echanges_left + 1;
        monster_hp := 0;
      end
    else
      monster_attack_text := "Bob-Omb prépare son attaque!";
  );
}

let goomba = {
  name = "Goombapointe";
  image = "pictures/goomba.png";
  vie = 70;
  degats = 5.;
  max_coups = 10;
  attaque = (fun modifier ->
    monster_attack_text := "Goombapointe attaque!";
    monster_attack_damage := !monster_attack_stat *. modifier;
  );
}

let bully = {
  name = "Bully";
  image = "pictures/bully.png";
  vie = 80;
  degats = 7.;
  max_coups = 15;
  attaque = (fun modifier ->
    monster_attack_text := "Bully attaque et obstrue le terrain!";
    monster_attack_damage := !monster_attack_stat *. modifier;
    let tmp = ref 0 in
    (* Bully pose 4 blocs gris sur le terrain *)
    while !tmp < 4 do
      let i = Random.int (terrain_size-1) in
      let j = Random.int (terrain_size-1) in
      print_endline ("Coordonnées de l'obstacle: " ^ string_of_int i ^ ", " ^ string_of_int j);
      if terrain.(i).(j) != Obstacle then
        begin
          terrain.(i).(j) <- Obstacle;
          tmp := !tmp + 1;
        end;
    done;
  );
}

let king_bill = {
  name = "King Bill";
  image = "pictures/king_bill.png";
  vie = 150;
  degats = 10.;
  max_coups = 20;
  attaque = (fun modifier ->
    monster_attack_text := "King Bill attaque!";
    monster_attack_damage := !monster_attack_stat *. modifier;
  );
}

let mont_pyjama = {
  name = "Mont Pyjama";
  image = "pictures/mont_pyjama.png";
  vie = 120;
  degats = 12.;
  max_coups = 20;
  attaque = (fun modifier ->
    monster_attack_text := "Mont Pyjama attaque et obstrue le terrain!";
    monster_attack_damage := !monster_attack_stat *. modifier;
    let tmp = ref 0 in
    (* Mont Pajama pose 6 blocs gris sur le terrain *)
    while !tmp < 6 do
      let i = Random.int (terrain_size-1) in
      let j = Random.int (terrain_size-1) in
      print_endline ("Coordonnées de l'obstacle: " ^ string_of_int i ^ ", " ^ string_of_int j);
      if terrain.(i).(j) != Obstacle then
        begin
          terrain.(i).(j) <- Obstacle;
          tmp := !tmp + 1;
        end;
    done;
  );
}

let all_monsters = [bob_omb; bully; goomba]
let all_bosses = [king_bill; mont_pyjama]

let current_monster = ref bob_omb (* Monstre actuel *)