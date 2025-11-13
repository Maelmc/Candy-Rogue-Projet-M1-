open GMain
open GdkKeysyms
open Util
open Monstres
open Jeu

let _ = GtkMain.Main.init ()

(*affiche le terrain de jeu*)
let rec affiche_terrain fenetre func =
  (*les lignes*)
  List.iter (fun child -> fenetre#remove child) fenetre#children;
  let vbox = GPack.vbox
    ~spacing:2
    ~packing:fenetre#add () in
  ignore (fenetre#connect#destroy ~callback:Main.quit);

  if !go_upgrade == true then
    begin
      let upgrade_label = GMisc.label
        ~text:"Choisis une amélioration:" 
        ~packing:vbox#add () in
      upgrade_label#misc#modify_fg [(`NORMAL, `NAME "white")];
      
      let hbox_choix = GPack.hbox
        ~spacing:2
        ~homogeneous:true
        ~packing:vbox#add () in
      ignore (vbox#connect#destroy ~callback:Main.quit);

      (* Bonus Rouge *)
      let red_bouton = GButton.button
        ~label:"Soin Rouge +5"
        ~packing:hbox_choix#add () in
      ignore (red_bouton#connect#clicked ~callback:(fun () ->
        red := !red +. 5.0;
        go_upgrade := false;
        affiche_terrain fenetre func
      ));
      red_bouton#misc#modify_fg [(`NORMAL, `NAME "red")];

      (* Bonus Bleu *)
      let blue_bouton = GButton.button
        ~label:"Puissance Bleu +5"
        ~packing:hbox_choix#add () in
      ignore (blue_bouton#connect#clicked ~callback:(fun () ->
        blue := !blue +. 5.0;
        go_upgrade := false;
        affiche_terrain fenetre func
      ));
      blue_bouton#misc#modify_fg [(`NORMAL, `NAME "cyan")];

      (* Bonus Vert *)
      let green_bouton = GButton.button
        ~label:"Puissance Vert +5"
        ~packing:hbox_choix#add () in
      ignore (green_bouton#connect#clicked ~callback:(fun () ->
        green := !green +. 5.0;
        go_upgrade := false;
        affiche_terrain fenetre func
      ));
      green_bouton#misc#modify_fg [(`NORMAL, `NAME "lime")];

      (* Bonus Jaune *)
      let yellow_bouton = GButton.button
        ~label:"Puissance Jaune +5"
        ~packing:hbox_choix#add () in
      ignore (yellow_bouton#connect#clicked ~callback:(fun () ->
        yellow := !yellow +. 5.0;
        go_upgrade := false;
        affiche_terrain fenetre func
      ));
      yellow_bouton#misc#modify_fg [(`NORMAL, `NAME "yellow")];

      (* Bonus PV *)
      let hp_bouton = GButton.button
        ~label:"PV +10"
        ~packing:hbox_choix#add () in
      ignore (hp_bouton#connect#clicked ~callback:(fun () ->
        player_max_hp := !player_max_hp + 10;
        player_hp := !player_hp + 10;
        go_upgrade := false;
        affiche_terrain fenetre func
      ));
      hp_bouton#misc#modify_fg [(`NORMAL, `NAME "pink")];

      (* Cacher aléatoirement 2 boutons d'amélioration *)
      let boutons = [red_bouton; blue_bouton; green_bouton; yellow_bouton; hp_bouton] in
      let hidden_indices = ref [] in
      while List.length !hidden_indices < 2 do
        let index = Random.int (List.length boutons) in
        if not (List.mem index !hidden_indices) then
          hidden_indices := index :: !hidden_indices
      done;
      List.iteri (fun i bouton ->
        if List.mem i !hidden_indices then
          bouton#misc#hide ()
      ) boutons;
    end
  
  else
    begin
      (* Bar du haut avec les PV du joueurs et de l'ennemi *)
      let hbox_ui = GPack.hbox
        ~spacing:2
        ~homogeneous:true
        ~packing:vbox#add () in
      ignore (vbox#connect#destroy ~callback:Main.quit);

      let text = ref ("Étage " ^ string_of_int !floor ^
        "\n" ^ !current_monster.name ^
        "\n\nVie du joueur: " ^ string_of_int !player_hp ^ "/" ^ string_of_int !player_max_hp ^
        "\nSoin Rouge: " ^ string_of_int (int_of_float !red) ^
        "\nPuissance Bleu: " ^ string_of_int (int_of_float !blue) ^
        "\nPuissance Vert: " ^ string_of_int (int_of_float !green) ^
        "\nPuissance Jaune: " ^ string_of_int (int_of_float !yellow) ^
        "\n\nVie de " ^ !current_monster.name ^ ": " ^ string_of_int !monster_hp ^
        "\nCoups restants: " ^ string_of_int !echanges_left) in
      if (!echange_count = 0) then
        text := !text ^ "\n\nUn " ^ !current_monster.name ^ " est apparu!"
      else
        text := !text ^ "\n\n" ^ "Vous infligez " ^ string_of_int !player_attack_damage ^ " dégâts!" ^
          "\n" ^ !monster_attack_text ^
          "\n" ^ !current_monster.name ^ " vous inflige " ^ string_of_int (int_of_float !monster_attack_damage )^ " dégâts!";

      (* Afficher le texte dans une zone de texte *)
      let textview = GText.view ~packing:hbox_ui#add () in
        textview#buffer#set_text !text;
        textview#set_editable false;
        textview#set_cursor_visible false;

      let image = GMisc.image ~file:!current_monster.image ~packing:hbox_ui#add () in
      image#set_pixel_size (20);

      if !game_over then
        begin
          let game_over_label = GMisc.label
            ~text:"Game Over!" 
            ~packing:vbox#add () in
          game_over_label#misc#modify_fg [(`NORMAL, `NAME "red")];
          
          let quit_bouton = GButton.button
            ~label:"Quitter"
            ~packing:vbox#add () in
          ignore (quit_bouton#connect#clicked ~callback:(fun () -> Main.quit ()));
          quit_bouton#misc#modify_bg [(`NORMAL, `NAME "red")];
          
          let restart_bouton = GButton.button
            ~label:"Recommencer"
            ~packing:vbox#add () in
          ignore (restart_bouton#connect#clicked ~callback:(fun () ->
            reset();
            affiche_terrain fenetre func
          ));
          restart_bouton#misc#modify_bg [(`NORMAL, `NAME "green")];
        end

      else
        begin
          (* Créer les boutons de couleur *)
          for i = 0 to terrain_size - 1 do
            (*les colonnes*)
            let hbox = GPack.hbox
              ~spacing:2
              ~homogeneous:true
              ~packing:vbox#add () in
            ignore (vbox#connect#destroy ~callback:Main.quit);

            for j = 0 to terrain_size - 1 do
              (* les boutons de couleur *)
              if (i,j) = !coord_click then
                let color = dark_color_to_gdkcolor terrain.(i).(j) in
                let button = GButton.button ~packing:hbox#add () in
                button#misc#modify_bg [(`NORMAL, color)];
                ignore (button#connect#clicked ~callback: (fun () -> func i j fenetre));

              else
                let color = color_to_gdkcolor terrain.(i).(j) in

                let button = GButton.button ~packing:hbox#add () in
                button#misc#modify_bg [(`NORMAL, color)];
                ignore (button#connect#clicked ~callback: (fun () -> func i j fenetre));
            done;
          done
        end;
    end

let rec click_bouton x y fenetre =
  if !coord_click = (-1, -1) then
    begin
      coord_click := (x, y);
      print_endline ("Coordonnées du premier bouton cliqué : " ^ string_of_int x ^ ", " ^ string_of_int y);
    end
  else
    begin
      print_endline ("Coordonnées du deuxième bouton cliqué : " ^ string_of_int x ^ ", " ^ string_of_int y);
      let (x1, y1) = !coord_click in
      check_loop x1 y1 x y;
      coord_click := (-1, -1);  (* Réinitialiser les coordonnées *)
    end;
  affiche_terrain fenetre click_bouton

(* Afficher la fenêtre et commencer le jeu *)
let creer_fenetre () =
  let width = cell_size*terrain_size in
  let height = width+cell_size in
  (* Créer la fenêtre principale *)
  let fenetre = GWindow.window ~width:width ~height:height ~title:"Candy Rogue" () in
  let vbox = GPack.vbox ~spacing:2 ~packing:fenetre#add () in
  ignore (fenetre#connect#destroy ~callback:Main.quit);

  (* Menu bar *)
  let menubar = GMenu.menu_bar ~packing:vbox#pack () in
  let factory = new GMenu.factory menubar in
  let accel_group = factory#accel_group in
  let file_menu = factory#add_submenu "File" in

  (* File menu *)
  let factory = new GMenu.factory file_menu ~accel_group in
  ignore (factory#add_item "Quit" ~key:_Q ~callback: Main.quit);
  affiche_terrain fenetre click_bouton;
  fenetre#add_accel_group accel_group;
  fenetre#show ();
  Main.main ()


(* Boucle qui vérifie le plateau de départ, le regénère si besoin, sinon démarre le jeu *)
let rec start_loop () =
  let alignements = check_alignements () in
  if alignements = [] then
    creer_fenetre ()
  else begin
    ignore(remove_alignements alignements);
    start_loop ()  (* Continuer après suppression des correspondances *)
  end


(* Démarrer le jeu *)
let () =
  Random.self_init ();
  generate_terrain ();
  set_monster ();
  start_loop ()