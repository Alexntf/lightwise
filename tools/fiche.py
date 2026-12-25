"""Écrit la fiche App Store en 6 langues et vérifie les limites d'Apple.
usage : fiche.py [NOM]"""
import sys
from pathlib import Path
NOM = sys.argv[1] if len(sys.argv) > 1 else "[NOM]"
R = Path(__file__).parent.parent / "appstore"
LIMITES = {"nom": 30, "sous-titre": 30, "promo": 170, "mots-cles": 100, "description": 4000}
F = {
"fr": ("Posemètre photo argentique", "Mesurez la lumière, lisez le réglage, prenez la photo. Pellicules, poses longues et chrono pour la nuit.",
"cellule,lumière,exposition,diaphragme,vitesse,iso,film,moyen format,120,35mm,pose longue,nuit,f16",
"""Un posemètre simple pour vos appareils argentiques. Visez, lisez l'ouverture et la vitesse, réglez votre appareil.

TROIS FAÇONS DE MESURER
• Conseil : 3 réglages justes, du fond flou au tout net.
• Ouverture : vous fixez le diaphragme, la vitesse suit.
• Vitesse : vous fixez la vitesse, le diaphragme suit.

COMPRENDRE L'EFFET SUR LA PHOTO
Chaque réglage dit ce qu'il change : fond flou ou net, mouvement figé, main levée ou trépied.

PELLICULES ET POSES LONGUES
Choisissez parmi 31 films Kodak, CineStill et Ilford. L'app règle l'ISO et corrige les poses de plus de 1 seconde. Quand le fabricant ne publie pas de chiffre, l'app écrit « estimé ».

CHRONO DE POSE B
Le chrono part sur le temps corrigé et prévient à l'ouverture et à la fermeture.

ET AUSSI
• Touchez l'image pour mesurer un point précis.
• Figez la mesure : elle reste sur l'écran verrouillé et dans la Dynamic Island.
• Correction d'exposition de −2 à +2.
• Cadre 35 mm ou 120.
• Mode Pro : seulement les réglages de votre appareil et de votre objectif.

SANS COMPTE, SANS PUBLICITÉ
L'app n'enregistre et n'envoie aucune image. Elle ne collecte aucune donnée.

La mesure se fait en lumière réfléchie, avec la caméra de l'iPhone. Comparez-la une fois à un posemètre sûr et ajustez-la dans les Réglages.

Les noms de films et d'appareils appartiennent à leurs propriétaires. Cette app n'est liée à aucun d'eux."""),
"en": ("Light meter for film cameras", "Meter the light, read the setting, take the photo. Film stocks, long exposures and a timer for the night.",
"exposure,aperture,shutter,iso,analog,35mm,120,medium format,bulb,timer,long exposure,reciprocity,ev",
"""A simple light meter for your film cameras. Aim, read the aperture and shutter speed, set your camera.

THREE WAYS TO METER
• Advice: 3 correct settings, from blurry backdrop to all sharp.
• Aperture: you set the aperture, the shutter speed follows.
• Shutter: you set the shutter speed, the aperture follows.

SEE WHAT IT DOES TO THE PHOTO
Each setting tells you what it changes: soft or sharp backdrop, frozen motion, handheld or tripod.

FILM STOCKS AND LONG EXPOSURES
Choose from 31 Kodak, CineStill and Ilford films. The app sets the ISO and corrects exposures longer than 1 second. When the maker publishes no figure, the app says “estimated”.

BULB TIMER
The timer starts from the corrected time and alerts you when to open and close the shutter.

ALSO
• Tap the image to meter a spot.
• Hold the reading: it stays on the Lock Screen and in the Dynamic Island.
• Exposure compensation from −2 to +2.
• 35mm or 120 frame.
• Pro mode: only the settings of your own camera and lens.

NO ACCOUNT, NO ADS
The app never saves or sends an image. It collects no data.

This is a reflected-light meter that uses the iPhone camera. Compare it once with a meter you trust and adjust it in Settings.

Film and camera names belong to their owners. This app is not affiliated with any of them."""),
"de": ("Belichtungsmesser für Film", "Licht messen, Einstellung ablesen, fotografieren. Filme, lange Belichtungen und ein Timer für die Nacht.",
"analog,blende,belichtung,verschlusszeit,iso,kleinbild,mittelformat,120,35mm,bulb,timer,licht,lw",
"""Ein einfacher Belichtungsmesser für deine Filmkameras. Zielen, Blende und Zeit ablesen, Kamera einstellen.

DREI ARTEN ZU MESSEN
• Empfehlung: 3 passende Einstellungen, von unscharfem Hintergrund bis alles scharf.
• Blende: Du legst die Blende fest, die Zeit folgt.
• Zeit: Du legst die Zeit fest, die Blende folgt.

WAS ES IM FOTO BEWIRKT
Jede Einstellung sagt, was sie ändert: Hintergrund weich oder scharf, Bewegung eingefroren, aus der Hand oder Stativ.

FILME UND LANGE BELICHTUNGEN
Wähle aus 31 Filmen von Kodak, CineStill und Ilford. Die App stellt die ISO ein und korrigiert Belichtungen über 1 Sekunde. Gibt es keine Angabe des Herstellers, steht „geschätzt“ dabei.

BULB-TIMER
Der Timer startet mit der korrigierten Zeit und meldet, wann du den Verschluss öffnest und schließt.

AUSSERDEM
• Tippe auf das Bild, um einen Punkt zu messen.
• Messung fixieren: Sie bleibt auf dem Sperrbildschirm und in der Dynamic Island.
• Belichtungskorrektur von −2 bis +2.
• Rahmen für 35 mm oder 120.
• Pro-Modus: nur die Einstellungen deiner Kamera und deines Objektivs.

OHNE KONTO, OHNE WERBUNG
Die App speichert und sendet kein Bild. Sie sammelt keine Daten.

Gemessen wird das reflektierte Licht mit der iPhone-Kamera. Vergleiche die Messung einmal mit einem Belichtungsmesser, dem du vertraust, und passe sie in den Einstellungen an.

Film- und Kameranamen gehören ihren Inhabern. Diese App steht mit keinem von ihnen in Verbindung."""),
"es": ("Fotómetro para película", "Mide la luz, lee el ajuste, haz la foto. Películas, exposiciones largas y un cronómetro para la noche.",
"analógica,exposición,diafragma,velocidad,obturador,iso,carrete,35mm,120,formato medio,bulb,luz,noche",
"""Un fotómetro sencillo para tus cámaras de película. Apunta, lee el diafragma y la velocidad, ajusta tu cámara.

TRES FORMAS DE MEDIR
• Consejo: 3 ajustes correctos, del fondo borroso a todo nítido.
• Diafragma: fijas el diafragma y la velocidad lo sigue.
• Velocidad: fijas la velocidad y el diafragma la sigue.

ENTIENDE EL EFECTO EN LA FOTO
Cada ajuste dice lo que cambia: fondo suave o nítido, acción congelada, a pulso o con trípode.

PELÍCULAS Y EXPOSICIONES LARGAS
Elige entre 31 películas Kodak, CineStill e Ilford. La app ajusta el ISO y corrige las exposiciones de más de 1 segundo. Si el fabricante no publica cifras, la app indica «estimado».

CRONÓMETRO PARA POSE B
Empieza con el tiempo corregido y te avisa cuándo abrir y cerrar el obturador.

ADEMÁS
• Toca la imagen para medir un punto.
• Fija la medición: se queda en la pantalla bloqueada y en la Dynamic Island.
• Compensación de exposición de −2 a +2.
• Marco de 35 mm o 120.
• Modo Pro: solo los ajustes de tu cámara y tu objetivo.

SIN CUENTA, SIN ANUNCIOS
La app no guarda ni envía ninguna imagen. No recoge ningún dato.

Mide la luz reflejada con la cámara del iPhone. Compárala una vez con un fotómetro de confianza y ajústala en Ajustes.

Los nombres de películas y cámaras pertenecen a sus dueños. Esta app no está vinculada a ninguno de ellos."""),
"it": ("Esposimetro per pellicola", "Misura la luce, leggi l'impostazione, scatta. Pellicole, pose lunghe e un timer per la notte.",
"analogica,esposizione,diaframma,tempo,otturatore,iso,rullino,35mm,120,medio formato,posa b,notte",
"""Un esposimetro semplice per le tue fotocamere a pellicola. Inquadra, leggi diaframma e tempo, imposta la fotocamera.

TRE MODI DI MISURARE
• Consiglio: 3 impostazioni corrette, dallo sfondo sfocato al tutto nitido.
• Diaframma: fissi il diaframma, il tempo segue.
• Tempo: fissi il tempo, il diaframma segue.

CAPISCI L'EFFETTO SULLA FOTO
Ogni impostazione dice cosa cambia: sfondo morbido o nitido, azione congelata, a mano libera o treppiede.

PELLICOLE E POSE LUNGHE
Scegli tra 31 pellicole Kodak, CineStill e Ilford. L'app imposta l'ISO e corregge le pose oltre 1 secondo. Se il produttore non pubblica dati, l'app scrive «stimato».

TIMER PER POSA B
Parte dal tempo corretto e ti avvisa quando aprire e chiudere l'otturatore.

INOLTRE
• Tocca l'immagine per misurare un punto.
• Blocca la misura: resta sulla schermata di blocco e nella Dynamic Island.
• Compensazione dell'esposizione da −2 a +2.
• Cornice 35 mm o 120.
• Modalità Pro: solo le impostazioni della tua fotocamera e del tuo obiettivo.

SENZA ACCOUNT, SENZA PUBBLICITÀ
L'app non salva e non invia nessuna immagine. Non raccoglie dati.

Misura la luce riflessa con la fotocamera dell'iPhone. Confrontala una volta con un esposimetro di cui ti fidi e regolala nelle Impostazioni.

I nomi di pellicole e fotocamere appartengono ai rispettivi proprietari. Questa app non è collegata a nessuno di loro."""),
"ja": ("フィルムカメラのための露出計", "光を測り、設定を読み、撮る。フィルム、長時間露光、夜のためのタイマー。",
"フィルム,絞り,シャッター,感度,中判,35mm,120,バルブ,長秒,夜景,測光,カメラ,ISO,タイマー",
"""フィルムカメラのためのシンプルな露出計です。向けて、絞りとシャッター速度を読み、カメラを設定するだけ。

3つの測り方
・おすすめ：背景ボケから全体にピントまで、適正な設定を3つ提案。
・絞り：絞りを決めると、シャッター速度が決まります。
・シャッター：速度を決めると、絞りが決まります。

写真への効果がわかる
背景のボケ、動きの止まり方、手持ちか三脚か。設定ごとに効果を表示します。

フィルムと長時間露光
Kodak、CineStill、Ilfordの31種類から選択。ISO感度を設定し、1秒を超える露光を補正します。メーカーが数値を公表していない場合は「推定」と表示します。

バルブタイマー
補正後の時間から始まり、シャッターを開けるときと閉じるときをお知らせします。

そのほか
・画面をタップしてスポット測光。
・測光値を固定すると、ロック画面とDynamic Islandに表示。
・−2から+2までの露出補正。
・35mmと120のフレーム。
・プロモード：お使いのカメラとレンズで使える設定だけを表示。

アカウント不要、広告なし
画像の保存や送信は行いません。データも収集しません。

iPhoneのカメラを使う反射光式の露出計です。信頼できる露出計と一度比べて、設定で調整してください。

フィルム名とカメラ名は各所有者に帰属します。本アプリはいずれとも関係ありません。"""),
}
for l, (st, pr, mc, de) in F.items():
    (R / l).mkdir(parents=True, exist_ok=True)
    for k, v in {"nom": NOM, "sous-titre": st, "promo": pr, "mots-cles": mc, "description": de}.items():
        assert len(v) <= LIMITES[k], (l, k, len(v)); (R / l / f"{k}.txt").write_text(v + "\n")
print(len(F), "langues, limites respectées")
