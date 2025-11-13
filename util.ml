type color = Red | Blue | Green | Yellow | N | Obstacle (*couleur des élément*)
type monster = {
  name: string;
  image: string;
  vie: int;
  degats: float;
  max_coups: int;
  attaque: float -> unit;
}


(* Variables pour le terrain *)
let terrain_size = 8  (*taille du terrain*)
let cell_size = 64  (*taille de chaque case*)
let terrain = Array.make_matrix terrain_size terrain_size Red
let coord_click = ref (-1, -1) (* Coordonnées du dernier bouton cliqué *)

(* Variables globales pour le jeu *)
let player_max_hp = ref 100  (* Vie max du joueur *)
let player_hp = ref 100  (* Vies du joueur 1 *)
let player_attack_damage = ref 0 (* Dégâts de l'attaque du joueur *)

let monster_hp = ref 100  (* Vies du l'ennemie *)
let monster_attack_stat = ref 1. (* Statistiques d'attaque du monstre *)
let monster_attack_text = ref "" (* Texte d'attaque du monstre *)
let monster_attack_damage = ref 0. (* Dégâts de l'attaque du monstre *)

let max_echanges = ref 2  (* Limite d'échanges *)
let echanges_left = ref 2  (* Compteur d'échanges restants *) 
let echange_count = ref 0 (* Compteur d'échanges effectués *)

let monster_is_boss = ref false (* Indique si le monstre est un boss *)
let bosses_killed_count = ref 0 (* Compteur de boss tués *)
let go_upgrade = ref false (* Indique si on doit afficher l'écran d'améliorations *)
let floor = ref 1
let game_over = ref false (* Indique si le jeu est terminé *)

(* La puissance de chaque couleur *)
let red = ref 5.0
let blue = ref 5.0
let green = ref 5.0
let yellow = ref 5.0


let string_of_color color =
  match color with
  | Red -> "R"
  | Blue -> "B"
  | Green -> "G"
  | Yellow -> "Y"
  | N -> "N"
  | Obstacle -> "O"

let color_to_gdkcolor color =
  match color with
  | Red -> `NAME "red"
  | Blue -> `NAME "blue"
  | Green -> `NAME "green"
  | Yellow -> `NAME "yellow"
  | N -> `NAME "white"
  | Obstacle -> `NAME "gray"

let dark_color_to_gdkcolor color =
  match color with
  | Red -> `NAME "darkred"
  | Blue -> `NAME "darkblue"
  | Green -> `NAME "darkgreen"
  | Yellow -> `NAME "goldenrod"
  | N -> `NAME "gray"
  | Obstacle -> `NAME "dimgray"

(* Initialiser un bonbon aléatoire *)
let random_couleur () =
  match Random.int 4 with
  | 0 -> Red
  | 1 -> Blue
  | 2 -> Green
  | _ -> Yellow