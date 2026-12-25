"""Écrit la fiche App Store en 6 langues et vérifie les limites d'Apple.
usage : fiche.py [NOM]"""
import sys
from pathlib import Path
NOM = sys.argv[1] if len(sys.argv) > 1 else "[NOM]"
R = Path(__file__).parent.parent / "appstore"
LIMITES = {"nom": 30, "sous-titre": 30, "promo": 170, "mots-cles": 100, "description": 4000}
F = {
"fr": ("Posemètre photo argentique", "Fond flou ou tout net ? Choisissez votre photo, l'app donne l'ouverture et la vitesse à régler sur votre appareil argentique.",
"cellule,lumière,exposition,diaphragme,vitesse,iso,film,moyen format,120,35mm,pose longue,nuit,f16",
"""Choisissez votre photo, pas des chiffres.

Visez la scène avec votre iPhone. L'app propose 3 réglages, du fond flou au tout net. Prenez celui qui fait la photo que vous voulez, puis reportez l'ouverture et la vitesse sur votre appareil argentique.

EN MOTS SIMPLES
Fond flou ou net. Mouvement figé ou non. À main levée ou sur trépied. Vous savez à quoi ressemblera la photo avant de déclencher.

VOUS PRÉFÉREZ DÉCIDER ?
• Ouverture : vous fixez le diaphragme, la vitesse suit.
• Vitesse : vous fixez la vitesse, le diaphragme suit.
Si le réglage ne convient pas à la lumière, l'app dit pourquoi et propose le plus proche.

LA NUIT AUSSI
Un guide montre, étape par étape, comment mesurer une ruelle éclairée par un lampadaire, avec ou sans neige.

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
"en": ("Light meter for film cameras", "Blurry backdrop or all sharp? Choose your photo, and the app gives the aperture and shutter speed to set on your film camera.",
"exposure,aperture,shutter,iso,analog,35mm,120,medium format,bulb,timer,long exposure,reciprocity,ev",
"""Choose your photo, not the numbers.

Aim your iPhone at the scene. The app offers 3 settings, from blurry backdrop to all sharp. Take the one that makes the photo you want, then set the aperture and shutter speed on your film camera.

IN PLAIN WORDS
Soft or sharp backdrop. Frozen motion or not. Handheld or tripod. You know what the photo will look like before you press the shutter.

PREFER TO DECIDE?
• Aperture: you set the aperture, the shutter speed follows.
• Shutter: you set the shutter speed, the aperture follows.
If a setting does not suit the light, the app says why and offers the closest one.

AT NIGHT TOO
A guide shows, step by step, how to meter an alley lit by a street lamp, with or without snow.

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
"de": ("Belichtungsmesser für Film", "Hintergrund unscharf oder alles scharf? Wähle dein Foto, die App nennt Blende und Zeit für deine Filmkamera.",
"analog,blende,belichtung,verschlusszeit,iso,kleinbild,mittelformat,120,35mm,bulb,timer,licht,lw",
"""Wähle dein Foto, nicht die Zahlen.

Richte dein iPhone auf das Motiv. Die App schlägt 3 Einstellungen vor, von unscharfem Hintergrund bis alles scharf. Nimm die, die zu deinem Foto passt, und stelle Blende und Zeit an deiner Filmkamera ein.

IN EINFACHEN WORTEN
Hintergrund weich oder scharf. Bewegung eingefroren oder nicht. Aus der Hand oder mit Stativ. Du weißt vor dem Auslösen, wie das Foto aussehen wird.

LIEBER SELBST ENTSCHEIDEN?
• Blende: Du legst die Blende fest, die Zeit folgt.
• Zeit: Du legst die Zeit fest, die Blende folgt.
Passt eine Einstellung nicht zum Licht, sagt die App warum und schlägt die nächstliegende vor.

AUCH NACHTS
Eine Anleitung zeigt Schritt für Schritt, wie du eine Gasse mit Straßenlaterne misst, mit oder ohne Schnee.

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
"es": ("Fotómetro para película", "¿Fondo borroso o todo nítido? Elige tu foto y la app te da el diafragma y la velocidad para tu cámara de película.",
"analógica,exposición,diafragma,velocidad,obturador,iso,carrete,35mm,120,formato medio,bulb,luz,noche",
"""Elige tu foto, no los números.

Apunta a la escena con tu iPhone. La app propone 3 ajustes, del fondo borroso a todo nítido. Quédate con el que hace la foto que quieres y pon el diafragma y la velocidad en tu cámara de película.

EN PALABRAS SENCILLAS
Fondo suave o nítido. Movimiento congelado o no. A pulso o con trípode. Sabes cómo será la foto antes de disparar.

¿PREFIERES DECIDIR TÚ?
• Diafragma: fijas el diafragma y la velocidad lo sigue.
• Velocidad: fijas la velocidad y el diafragma la sigue.
Si un ajuste no encaja con la luz, la app dice por qué y propone el más cercano.

TAMBIÉN DE NOCHE
Una guía muestra paso a paso cómo medir un callejón iluminado por una farola, con o sin nieve.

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
"it": ("Esposimetro per pellicola", "Sfondo sfocato o tutto nitido? Scegli la tua foto: l'app ti dà diaframma e tempo per la tua fotocamera a pellicola.",
"analogica,esposizione,diaframma,tempo,otturatore,iso,rullino,35mm,120,medio formato,posa b,notte",
"""Scegli la tua foto, non i numeri.

Inquadra la scena con l'iPhone. L'app propone 3 impostazioni, dallo sfondo sfocato al tutto nitido. Prendi quella che fa la foto che vuoi, poi imposta diaframma e tempo sulla tua fotocamera a pellicola.

IN PAROLE SEMPLICI
Sfondo morbido o nitido. Movimento congelato o no. A mano libera o su treppiede. Sai come sarà la foto prima di scattare.

PREFERISCI DECIDERE TU?
• Diaframma: fissi il diaframma, il tempo segue.
• Tempo: fissi il tempo, il diaframma segue.
Se un'impostazione non è adatta alla luce, l'app dice perché e propone la più vicina.

ANCHE DI NOTTE
Una guida mostra passo per passo come misurare un vicolo illuminato da un lampione, con o senza neve.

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
"ja": ("フィルムカメラのための露出計", "背景をぼかす？全体をくっきり？撮りたい写真を選ぶと、フィルムカメラに合わせる絞りとシャッター速度がわかります。",
"フィルム,絞り,シャッター,感度,中判,35mm,120,バルブ,長秒,夜景,測光,カメラ,ISO,タイマー",
"""数字ではなく、撮りたい写真を選ぶ。

iPhoneを被写体に向けると、背景ボケから全体くっきりまで、3つの設定を提案します。撮りたい写真に合うものを選び、絞りとシャッター速度をフィルムカメラに合わせるだけ。

わかりやすい言葉で
背景はぼけるか、くっきりか。動きは止まるか。手持ちか、三脚か。シャッターを切る前に、どんな写真になるかがわかります。

自分で決めたいときは
・絞り：絞りを決めると、シャッター速度が決まります。
・シャッター：速度を決めると、絞りが決まります。
光に合わない設定のときは、理由と一番近い設定を表示します。

夜も
街灯に照らされた路地の測り方を、雪のあるときもないときも、手順でご案内します。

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
