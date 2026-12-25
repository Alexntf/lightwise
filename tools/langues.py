"""Écrit les catalogues de textes : fr|en|de|es|it|ja, une ligne par texte."""
import json
import os
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/'
L=['en','de','es','it','ja']
T='''
%@ IL|%@ EV|%@ LW|%@ EV|%@ EV|%@ EV
%@ IL à 100 ISO|EV %@ at ISO 100|LW %@ bei ISO 100|EV %@ a ISO 100|EV %@ a ISO 100|EV %@（ISO 100）
%@ ISO|ISO %@|ISO %@|ISO %@|ISO %@|ISO %@
%@ min|%@ min|%@ min|%@ min|%@ min|%@分
%@ min %@ s|%@ min %@ s|%@ min %@ s|%@ min %@ s|%@ min %@ s|%@分%@秒
%@ s|%@ s|%@ s|%@ s|%@ s|%@秒
%@ à %@|%@ to %@|%@ bis %@|%@ a %@|da %@ a %@|%@〜%@
%@ à %@ + B|%@ to %@ + B|%@ bis %@ + B|%@ a %@ + B|da %@ a %@ + B|%@〜%@ + B
%@, correction %@|%@, compensation %@|%@, Korrektur %@|%@, compensación %@|%@, compensazione %@|%@、露出補正 %@
photo un peu plus claire (+%@)|slightly brighter photo (+%@)|Foto etwas heller (+%@)|foto algo más clara (+%@)|foto un po' più chiara (+%@)|写真が少し明るめ (+%@)
photo un peu plus sombre (−%@)|slightly darker photo (−%@)|Foto etwas dunkler (−%@)|foto algo más oscura (−%@)|foto un po' più scura (−%@)|写真が少し暗め (−%@)
Annuler le point|Clear the spot|Messpunkt aufheben|Quitar el punto|Annulla il punto|測光点を解除
Aperçu. Touchez pour mesurer un point.|Preview. Tap to meter a spot.|Vorschau. Tippe, um einen Punkt zu messen.|Vista previa. Toca para medir un punto.|Anteprima. Tocca per misurare un punto.|プレビュー。タップした点を測光します。
Approchez-vous|Move closer|Geh näher heran|Acércate|Avvicinati|近づく
Ce que lit la caméra|What the camera reads|Was die Kamera misst|Lo que lee la cámara|Cosa legge la fotocamera|カメラの読み取り値
Choisissez la correction|Choose the compensation|Wähle die Korrektur|Elige la compensación|Scegli la compensazione|露出補正を選ぶ
Comment calibrer|How to calibrate|So kalibrierst du|Cómo calibrar|Come calibrare|校正のしかた
Conseil|Advice|Empfehlung|Consejo|Consiglio|おすすめ
Corr.|Comp.|Korr.|Comp.|Comp.|補正
Correction %@ encore active|Compensation %@ still on|Korrektur %@ noch aktiv|Compensación %@ activa|Compensazione %@ attiva|露出補正 %@ のままです
Correction d'exposition|Exposure compensation|Belichtungskorrektur|Compensación de exposición|Compensazione dell'esposizione|露出補正
Correction d'exposition, %@|Exposure compensation, %@|Belichtungskorrektur, %@|Compensación de exposición, %@|Compensazione dell'esposizione, %@|露出補正、%@
Diaphragme|Aperture|Blende|Diafragma|Diaframma|絞り
Démarrage…|Starting…|Startet…|Iniciando…|Avvio…|起動中…
En attente d'une mesure…|Waiting for a reading…|Warte auf eine Messung…|Esperando una medición…|In attesa di una misura…|測光を待っています…
En plein soleil, ombres nettes, visez une scène moyenne. La mesure doit donner IL 15 à 100 ISO, plutôt 14 en hiver. Réglez le curseur jusqu'à cette valeur.|In full sun with crisp shadows, aim at an average scene. The reading should be EV 15 at ISO 100, closer to 14 in winter. Move the slider until it matches.|Richte das iPhone bei praller Sonne und harten Schatten auf ein durchschnittliches Motiv. Die Messung soll LW 15 bei ISO 100 ergeben, im Winter eher 14. Stell den Regler auf diesen Wert ein.|A pleno sol, con sombras nítidas, apunta a una escena media. La medición debe dar EV 15 a ISO 100, más bien 14 en invierno. Mueve el control hasta ese valor.|In pieno sole, con ombre nette, inquadra una scena media. La misura deve dare EV 15 a ISO 100, piuttosto 14 in inverno. Sposta il cursore fino a questo valore.|快晴で影がくっきり出るときに、平均的な明るさの場所へ向けます。ISO 100でEV 15、冬は14くらいになるのが目安です。その値になるまでスライダーを動かしてください。
Entrée caméra refusée.|Camera input refused.|Kamera-Eingang abgelehnt.|Entrada de cámara rechazada.|Ingresso fotocamera rifiutato.|カメラ入力を使用できません。
Figer|Hold|Fixieren|Fijar|Blocca|固定
Figé à %@|Held at %@|Fixiert um %@|Fijado a las %@|Bloccato alle %@|%@に固定
Figé à %@ · ancien|Held at %@ · old|Fixiert um %@ · alt|Fijado a las %@ · antiguo|Bloccato alle %@ · vecchio|%@に固定 · 古い値
Fond noir, sujet sombre, ambiance de nuit.|Black background, dark subject, night mood.|Schwarzer Hintergrund, dunkles Motiv, Nachtstimmung.|Fondo negro, sujeto oscuro, ambiente nocturno.|Sfondo nero, soggetto scuro, atmosfera notturna.|黒い背景、暗い被写体、夜の雰囲気。
Garder|Keep|Behalten|Mantener|Tieni|このまま
Guide|Guide|Anleitung|Guía|Guida|ガイド
Hors de la plage fiable du capteur|Outside the sensor's reliable range|Außerhalb des verlässlichen Messbereichs|Fuera del rango fiable del sensor|Fuori dal campo affidabile del sensore|センサーの測光範囲外です
IL|EV|LW|EV|EV|EV
ISO de la pellicule|Film ISO|ISO des Films|ISO de la película|ISO della pellicola|フィルムのISO感度
L'app a besoin de la caméra pour mesurer la lumière.|The app needs the camera to measure light.|Die App braucht die Kamera, um das Licht zu messen.|La app necesita la cámara para medir la luz.|L'app ha bisogno della fotocamera per misurare la luce.|光を測るにはカメラへのアクセスが必要です。
La mesure est en lumière réfléchie, comme la cellule d'un appareil photo. Une scène très claire ou très sombre trompe la mesure : visez un gris moyen, ou la paume de votre main en ajoutant 1 IL.|This is a reflected-light reading, like the meter in a camera. A very bright or very dark scene fools it: aim at a mid grey, or at the palm of your hand and add 1 EV.|Gemessen wird das reflektierte Licht, wie beim Belichtungsmesser einer Kamera. Sehr helle oder sehr dunkle Motive täuschen die Messung: Miss ein mittleres Grau an, oder deine Handfläche und gib 1 LW dazu.|La medición es de luz reflejada, como la del fotómetro de una cámara. Una escena muy clara o muy oscura la engaña: apunta a un gris medio, o a la palma de tu mano sumando 1 EV.|La misura è in luce riflessa, come l'esposimetro di una fotocamera. Una scena molto chiara o molto scura la inganna: punta un grigio medio, o il palmo della mano aggiungendo 1 EV.|カメラの内蔵露出計と同じ反射光式です。とても明るい場面や暗い場面では値がずれます。中間のグレーを測るか、手のひらを測って1 EV加えてください。
La mesure ne bouge plus, même si vous reculez.|The reading stays put, even if you step back.|Der Messwert bleibt stehen, auch wenn du zurückgehst.|La medición ya no cambia, aunque te alejes.|La misura non cambia più, anche se ti allontani.|離れても測光値は変わりません。
La neige est blanche : sans +1, elle sortirait grise.|Snow is white: without +1 it would come out grey.|Schnee ist weiß: Ohne +1 würde er grau.|La nieve es blanca: sin +1 saldría gris.|La neve è bianca: senza +1 verrebbe grigia.|雪は白いもの。+1にしないと灰色に写ります。
Le sol doit remplir l'image, sans la lampe ni votre ombre.|The ground should fill the frame, without the lamp or your shadow.|Der Boden soll das Bild füllen, ohne Lampe und ohne deinen Schatten.|El suelo debe llenar la imagen, sin la farola ni tu sombra.|Il suolo deve riempire l'immagine, senza il lampione né la tua ombra.|街灯や自分の影を入れず、地面で画面を満たします。
Mesure actuelle|Current reading|Aktuelle Messung|Medición actual|Misura attuale|現在の測光値
Mesurer|Meter|Messen|Medir|Misura|測る
Dernière mesure|Last reading|Letzte Messung|Última medición|Ultima misura|最後の測光
Votre réglage. Un appui relance une mesure.|Your setting. Tap to meter again.|Deine Einstellung. Tippen misst neu.|Tu ajuste. Toca para medir otra vez.|I tuoi valori. Tocca per misurare di nuovo.|設定を表示。タップで測り直します。
Remesurer|Meter again|Neu messen|Medir otra vez|Misura di nuovo|測り直す
Mesurer une ruelle la nuit|Metering an alley at night|Eine Gasse bei Nacht messen|Medir un callejón de noche|Misurare un vicolo di notte|夜の路地を測る
Mesure…|Metering…|Messung…|Midiendo…|Misuro…|測光中…
Neige|Snow|Schnee|Nieve|Neve|雪
Neige, contre-jour, néons dans le cadre.|Snow, backlight, neon signs in the frame.|Schnee, Gegenlicht, Neonlichter im Bild.|Nieve, contraluz, neones en el encuadre.|Neve, controluce, neon nell'inquadratura.|雪、逆光、画面内のネオン。
Ouverture|Aperture|Blende|Diafragma|Diaframma|絞り
Ouvrir les réglages|Open Settings|Einstellungen öffnen|Abrir Ajustes|Apri Impostazioni|設定を開く
Pas de caméra arrière disponible.|No rear camera available.|Keine Rückkamera verfügbar.|No hay cámara trasera disponible.|Nessuna fotocamera posteriore disponibile.|背面カメラを使用できません。
Pas encore de mesure.|No reading yet.|Noch keine Messung.|Aún no hay medición.|Ancora nessuna misura.|まだ測光していません。
Passer à %@|Switch to %@|Wechseln zu %@|Cambiar a %@|Passa a %@|%@ に変更
Photo plus claire|Brighter photo|Helleres Foto|Foto más clara|Foto più chiara|明るい写真に
Photo plus sombre|Darker photo|Dunkleres Foto|Foto más oscura|Foto più scura|暗い写真に
Remettre à 0|Reset to 0|Auf 0 setzen|Poner a 0|Riporta a 0|0に戻す
Remettre à zéro|Reset|Zurücksetzen|Poner a cero|Azzera|リセット
Reprendre|Resume|Weiter|Reanudar|Riprendi|再開
Revenez à votre place et cadrez|Go back to your spot and frame|Geh zurück und wähle den Ausschnitt|Vuelve a tu sitio y encuadra|Torna al tuo posto e inquadra|元の位置に戻って構図を決める
Ruelle la nuit|Alley at night|Gasse bei Nacht|Callejón de noche|Vicolo di notte|夜の路地
Réglage du capteur|Sensor adjustment|Sensor-Abgleich|Ajuste del sensor|Regolazione del sensore|センサーの調整
Réglages|Settings|Einstellungen|Ajustes|Impostazioni|設定
Sensibilité|Sensitivity|Empfindlichkeit|Sensibilidad|Sensibilità|感度
Sinon, comparez à un posemètre dont vous êtes sûr et reportez l'écart.|Or compare with a light meter you trust and enter the difference.|Oder vergleiche mit einem Belichtungsmesser, dem du vertraust, und stell die Differenz ein.|O compara con un fotómetro de confianza y ajusta la diferencia.|Oppure confronta con un esposimetro di cui ti fidi e imposta la differenza.|または、信頼できる露出計と比べて差を設定してください。
Sol ou mur|Ground or wall|Boden oder Wand|Suelo o pared|Suolo o muro|地面や壁
Souvent plus lent que 1/30 : trépied, ou appareil posé.|Often slower than 1/30: use a tripod, or rest the camera on something.|Oft länger als 1/30: Stativ nehmen oder Kamera auflegen.|A menudo más lento que 1/30: trípode, o cámara apoyada.|Spesso più lento di 1/30: treppiede, o fotocamera appoggiata.|1/30より遅くなりがち。三脚を使うか、カメラを置いて撮ります。
Terminé|Done|Fertig|OK|Fine|完了
Touchez cette zone, puis « Figer »|Tap that area, then “Hold”|Tippe auf diese Stelle, dann „Fixieren“|Toca esa zona y luego «Fijar»|Tocca quella zona, poi «Blocca»|そこをタップして「固定」
Touchez pour mesurer un point|Tap to meter a spot|Tippen, um einen Punkt zu messen|Toca para medir un punto|Tocca per misurare un punto|タップした点を測光
Trop de lumière : film plus lent ou filtre gris|Too bright: slower film or ND filter|Zu hell: langsamerer Film oder Graufilter|Demasiada luz: película más lenta o filtro ND|Troppa luce: pellicola più lenta o filtro ND|明るすぎ：低感度フィルムかNDフィルターを
Trop de lumière pour ce film,\\nmême à %@.|Too bright for this film,\\neven at %@.|Zu hell für diesen Film,\\nselbst bei %@.|Demasiada luz para esta película,\\nincluso a %@.|Troppa luce per questa pellicola,\\nanche a %@.|このフィルムには明るすぎます。\\n%@でも足りません。
Trop de lumière à %@ : %@ ne suffit pas|Too bright at %@: %@ isn't enough|Zu hell bei %@: %@ reicht nicht|Demasiada luz a %@: %@ no basta|Troppa luce a %@: %@ non basta|%@では明るすぎ：%@でも足りない
Trop sombre : pose B, en mode Ouverture|Too dark: use Bulb (B), in Aperture mode|Zu dunkel: Stellung B, im Modus Blende|Muy oscuro: pose B, en modo Diafragma|Troppo buio: posa B, in modo Diaframma|暗すぎ：「絞り」モードでバルブ(B)撮影を
Trop sombre à %@ : %@ ne suffit pas|Too dark at %@: %@ isn't enough|Zu dunkel bei %@: %@ reicht nicht|Muy oscuro a %@: %@ no basta|Troppo buio a %@: %@ non basta|%@では暗すぎ：%@でも足りない
Trop sombre à %@ : il faudrait %@ en pose B|Too dark at %@: needs %@ on Bulb (B)|Zu dunkel bei %@: %@ auf B nötig|Muy oscuro a %@: harían falta %@ en B|Troppo buio a %@: servirebbero %@ in posa B|%@では暗すぎ：バルブで%@必要
Visez le sol éclairé, pas la lampe|Aim at the lit ground, not the lamp|Miss den beleuchteten Boden, nicht die Lampe|Apunta al suelo iluminado, no a la farola|Punta il suolo illuminato, non il lampione|街灯ではなく、照らされた地面を測る
Vitesse|Shutter|Zeit|Velocidad|Tempo|シャッター
bougé|camera shake|verwackelt|trepidación|mosso|ブレ
ciel couvert|overcast|bedeckter Himmel|cielo cubierto|cielo coperto|曇り
conseillé|suggested|empfohlen|recomendado|consigliato|おすすめ
fond adouci|soft backdrop|hinten weich|fondo suave|sfondo morbido|背景ややボケ
fond flou|blurry backdrop|hinten unscharf|fondo borroso|sfondo sfocato|背景ボケ
fond lisible|clear backdrop|hinten erkennbar|fondo legible|sfondo leggibile|背景もわかる
intérieur très clair|very bright interior|sehr heller Innenraum|interior muy luminoso|interno molto luminoso|とても明るい室内
intérieur éclairé|lit interior|beleuchteter Innenraum|interior iluminado|interno illuminato|照明のある室内
main levée|handheld|aus der Hand|a pulso|a mano libera|手持ち
mouvement figé|frozen motion|eingefroren|acción congelada|azione congelata|動きが止まる
ne bougez pas|hold still|ruhig halten|no te muevas|resta fermo|ブレ注意
nuit|night|Nacht|noche|notte|夜
ombre, ou fin de journée|shade, or late afternoon|Schatten oder später Nachmittag|sombra, o final del día|ombra, o fine giornata|日陰、または夕方
plein soleil|full sun|pralle Sonne|pleno sol|pieno sole|快晴
plein soleil sur neige ou sable|full sun on snow or sand|pralle Sonne auf Schnee oder Sand|pleno sol sobre nieve o arena|pieno sole su neve o sabbia|快晴の雪や砂浜
rue de nuit|street at night|Straße bei Nacht|calle de noche|strada di notte|夜の街
sous-exposé de %@ IL|underexposed by %@ EV|%@ LW unterbelichtet|subexpuesto %@ EV|sottoesposto di %@ EV|露出アンダー %@ EV
surexposé de %@ IL|overexposed by %@ EV|%@ LW überbelichtet|sobreexpuesto %@ EV|sovraesposto di %@ EV|露出オーバー %@ EV
tout net|all sharp|alles scharf|todo nítido|tutto nitido|全体にピント
trépied|tripod|Stativ|trípode|treppiede|三脚
À quelques pas du lampadaire : ni juste dessous, ni dans l'ombre.|A few steps from the street lamp: not right under it, not in the shadow.|Ein paar Schritte von der Laterne: nicht direkt darunter, nicht im Schatten.|A unos pasos de la farola: ni justo debajo, ni en la sombra.|A qualche passo dal lampione: né proprio sotto, né nell'ombra.|街灯から数歩離れた所。真下でも影の中でもない場所です。
À régler une fois. Positif = photos plus sombres, à l'inverse du bouton « Corr. ».|Set it once. Positive = darker photos, the opposite of the “Comp.” button.|Einmal einstellen. Positiv = dunklere Fotos, umgekehrt zur Taste „Korr.“.|Se ajusta una vez. Positivo = fotos más oscuras, al revés que el botón «Comp.».|Da regolare una volta. Positivo = foto più scure, al contrario del pulsante «Comp.».|設定は一度だけ。プラスで写真は暗くなります（「補正」ボタンとは逆）。
À savoir|Good to know|Gut zu wissen|Conviene saber|Da sapere|知っておきたいこと
Écart automatisme|Auto exposure offset|Abweichung der Automatik|Desvío del automatismo|Scarto dell'automatismo|自動露出との差
%@ : %@|%@: %@|%@: %@|%@: %@|%@: %@|%@：%@
%@ : %@ mesurées, posez %@|%@: metered %@, expose %@|%@: gemessen %@, belichte %@|%@: medido %@, expón %@|%@: misurato %@, esponi %@|%@：測光 %@ → 露光 %@
%@ : %@, estimé|%@: %@, estimated|%@: %@, geschätzt|%@: %@, estimado|%@: %@, stimato|%@：%@（推定）
%@%@. Changer la sensibilité ou la pellicule.|%@%@. Change film speed or film.|%@%@. Empfindlichkeit oder Film ändern.|%@%@. Cambiar la sensibilidad o la película.|%@%@. Cambia sensibilità o pellicola.|%@%@。感度またはフィルムを変更
Ajouter|Add|Hinzufügen|Añadir|Aggiungi|追加
Ajouter un appareil|Add a camera|Kamera hinzufügen|Añadir una cámara|Aggiungi una fotocamera|カメラを追加
Ajouter un autre objectif|Add another lens|Anderes Objektiv hinzufügen|Añadir otro objetivo|Aggiungi un altro obiettivo|別のレンズを追加
Appareil|Camera|Kamera|Cámara|Fotocamera|カメラ
Arrêter|Stop|Stopp|Parar|Ferma|停止
Autre|Other|Andere|Otra|Altro|その他
Change le cadre|Changes the frame|Ändert den Rahmen|Cambia el marco|Cambia la cornice|フレームを切り替えます
Chiffres gravés sur la bague|Numbers engraved on the ring|Eingravierte Zahlen auf dem Ring|Números grabados en el anillo|Numeri incisi sulla ghiera|リングに刻まれた数字
Choisir|Choose|Wählen|Elegir|Scegli|選択
Choisir un objectif|Choose a lens|Objektiv wählen|Elegir un objetivo|Scegli un obiettivo|レンズを選択
Choisissez votre appareil et votre objectif : l'app ne propose que leurs réglages.|Choose your camera and lens: the app then suggests only their settings.|Wähle Kamera und Objektiv: Die App schlägt dann nur deren Einstellungen vor.|Elige tu cámara y tu objetivo: la app solo propone sus ajustes.|Scegli fotocamera e obiettivo: l'app propone solo le loro impostazioni.|カメラとレンズを選ぶと、その機種で使える設定だけを提案します。
Choisissez votre pellicule : au-delà de 1 s, elle demande plus de temps.|Choose your film: past 1 s, it needs more time.|Wähle deinen Film: Über 1 s braucht er mehr Zeit.|Elige tu película: a más de 1 s, necesita más tiempo.|Scegli la pellicola: oltre 1 s richiede più tempo.|フィルムを選んでください。1秒を超えると、より長い露光が必要です。
Corriger|Correct|Korrigieren|Corregir|Correggi|修正
Démarrer|Start|Start|Empezar|Avvia|開始
Elle règle l'ISO et corrige les poses de plus de 1 s.|It sets the ISO and corrects exposures longer than 1 s.|Er stellt die ISO ein und korrigiert Belichtungen über 1 s.|Ajusta el ISO y corrige las exposiciones de más de 1 s.|Imposta l'ISO e corregge le pose oltre 1 s.|ISO感度を設定し、1秒を超える露光を補正します。
Enregistrer|Save|Sichern|Guardar|Salva|保存
Fermez|Close|Zu|Cierra|Chiudi|閉じる
Fermez l'obturateur|Close the shutter|Verschluss schließen|Cierra el obturador|Chiudi l'otturatore|シャッターを閉じてください
Focale|Focal length|Brennweite|Focal|Focale|焦点距離
Focale ou nom : 35, Summicron…|Focal length or name: 35, Summicron…|Brennweite oder Name: 35, Summicron…|Focal o nombre: 35, Summicron…|Focale o nome: 35, Summicron…|焦点距離か名前：35、Summicron…
Format|Format|Format|Formato|Formato|フォーマット
La plus lente|Slowest|Längste|Más lenta|Più lento|最も遅い速度
La plus rapide|Fastest|Kürzeste|Más rápida|Più veloce|最も速い速度
Marque ou modèle|Brand or model|Marke oder Modell|Marca o modelo|Marca o modello|メーカーまたは機種
Mes appareils|My cameras|Meine Kameras|Mis cámaras|Le mie fotocamere|マイカメラ
Mes objectifs|My lenses|Meine Objektive|Mis objetivos|I miei obiettivi|マイレンズ
Mesuré : %@|Metered: %@|Gemessen: %@|Medido: %@|Misurato: %@|測光値：%@
Mode Pro|Pro mode|Pro-Modus|Modo Pro|Modalità Pro|プロモード
Moins de temps|Less time|Weniger Zeit|Menos tiempo|Meno tempo|時間を減らす
Mon appareil n'est pas dans la liste|My camera isn't listed|Meine Kamera fehlt in der Liste|Mi cámara no está en la lista|La mia fotocamera non è in elenco|一覧にないカメラを追加
Monture|Mount|Bajonett|Montura|Attacco|マウント
Nom de l'appareil|Camera name|Name der Kamera|Nombre de la cámara|Nome della fotocamera|カメラ名
Normal|Normal|Normal|Normal|Normale|標準
Nouvel appareil|New camera|Neue Kamera|Nueva cámara|Nuova fotocamera|新しいカメラ
Nouvel objectif|New lens|Neues Objektiv|Nuevo objetivo|Nuovo obiettivo|新しいレンズ
Objectif|Lens|Objektiv|Objetivo|Obiettivo|レンズ
Objectif fixe|Fixed lens|Festes Objektiv|Objetivo fijo|Obiettivo fisso|レンズ固定式
Objectif · %@|Lens · %@|Objektiv · %@|Objetivo · %@|Obiettivo · %@|レンズ · %@
Obturateur ouvert|Shutter open|Verschluss offen|Obturador abierto|Otturatore aperto|シャッター開放中
Ouvertures gravées|Engraved apertures|Eingravierte Blenden|Diafragmas grabados|Diaframmi incisi|刻印された絞り値
Ouvrir le chrono|Open the timer|Timer öffnen|Abrir el cronómetro|Apri il timer|タイマーを開く
Pellicule|Film|Film|Película|Pellicola|フィルム
Pellicule et ISO|Film and ISO|Film und ISO|Película e ISO|Pellicola e ISO|フィルムとISO感度
Plus de temps|More time|Mehr Zeit|Más tiempo|Più tempo|時間を増やす
Plus grande ouverture|Widest aperture|Größte Blende|Mayor apertura|Apertura massima|開放絞り
Plus petite ouverture|Smallest aperture|Kleinste Blende|Menor apertura|Apertura minima|最小絞り
Pose B|Bulb (B)|Bulb (B)|Pose B|Posa B|バルブ（B）
Pose longue : le film demande plus de %@|Long exposure: film needs more than %@|Langzeit: Der Film braucht mehr als %@|Exposición larga: la película pide más de %@|Posa lunga: la pellicola chiede più di %@|長時間露光：フィルムには%@より長い露光が必要
Pour assurer, refaites la photo avec le double.|To be safe, take a second photo at twice the time.|Zur Sicherheit ein zweites Foto mit doppelter Zeit machen.|Para asegurar, repite la foto con el doble de tiempo.|Per sicurezza, rifai la foto con il doppio del tempo.|念のため、2倍の時間でもう1枚撮りましょう。
Préparez-vous|Get ready|Mach dich bereit|Prepárate|Preparati|準備してください
Recommencer|Start again|Noch einmal|Repetir|Ricomincia|もう一度
Retirer|Remove|Entfernen|Quitar|Rimuovi|削除
Sans pellicule précise|No specific film|Kein bestimmter Film|Sin película concreta|Nessuna pellicola specifica|フィルム指定なし
Série|Series|Reihe|Serie|Serie|系列
Touchez un chiffre pour l'ajouter ou le retirer.|Tap a number to add or remove it.|Tippe auf eine Zahl, um sie hinzuzufügen oder zu entfernen.|Toca un número para añadirlo o quitarlo.|Tocca un numero per aggiungerlo o toglierlo.|数字をタップして追加または削除します。
Vitesses|Shutter speeds|Verschlusszeiten|Velocidades|Tempi|シャッター速度
À comparer avec la bague|Compare with the ring|Mit dem Ring vergleichen|Comparar con el anillo|Da confrontare con la ghiera|リングと照合してください
À vérifier sur l'appareil|Check on the camera|An der Kamera prüfen|Comprobar en la cámara|Da verificare sulla fotocamera|カメラで確認してください
'''
C={'IL':'Indice de lumination : EV, LW en allemand.','%@ s':'Une durée en secondes : « 8 s ».','%@ min':'Une durée en minutes.',
 '%@ ISO':'Sensibilité du film.','%@ IL':'Un écart en IL : « +0,3 IL ».','%@ à %@':'Ouvertures extrêmes : « f/3,5 à f/32 ».',
 '%@ à %@ + B':'Vitesses extrêmes et pose B : « 1s à 1/500 + B ».','%@ : %@, %@.':'Appareil, ouvertures, vitesses.',
 'Conseil':'Nom de mode. Court : trois modes sur une ligne.','Ouverture':'Nom de mode. Court : trois modes sur une ligne.','Vitesse':'Nom de mode. Court : trois modes sur une ligne.',
 'Corr.':'Bouton de 60 points de large.','Trop de lumière à %@ : %@ ne suffit pas':'Un réglage choisi, puis l’autre à son extrême : diaphragme et vitesse, ou l’inverse.',
 'La plus lente':'Vitesse d’obturation.','La plus rapide':'Vitesse d’obturation.','Série':'Série des vitesses gravées.','Autre':'Autre monture d’objectif.',
 'bougé':'Bout de la bague des vitesses.','Figer':'Bouton : bloque la mesure.','Reprendre':'Bouton : reprend la mesure.'}
def write(path,rows,src=False):
    d={}
    for k,vals,fr in rows:
        assert k not in d,k
        e={}
        if k in C: e['comment']=C[k]
        e['extractionState']='manual'
        n=k.count('%@')
        loc=dict(zip(L,vals))
        if fr: loc['fr']=fr
        assert len(vals)==5 and all(vals),k
        out={}
        for l in sorted(loc):
            v=loc[l]
            if n>1 and '$' not in v:
                i=0
                while '%@' in v: i+=1; v=v.replace('%@','%%%d$@'%i,1)
            out[l]={'stringUnit':{'state':'translated','value':v}}
        e['localizations']=out; d[k]=e
    s=json.dumps({'sourceLanguage':'fr','strings':{k:d[k] for k in sorted(d)},'version':'1.0'},ensure_ascii=False,indent=2,separators=(',',' : '))
    open(R+path,'w').write(s+'\n')
rows=[]
for line in T.strip().split('\n'):
    p=[x.replace('\\\\n','\n').replace('\\n','\n') for x in line.split('|')]
    assert len(p)==6,line
    rows.append((p[0],p[1:],None))
write('Shared/Localizable.xcstrings',rows)
name=('CFBundleDisplayName',['Lightwise']*5,'Lightwise')
write('Widget/InfoPlist.xcstrings',[name])
write('Sources/InfoPlist.xcstrings',[name,('NSCameraUsageDescription',[
 'The camera is only used to measure light. No image is saved or sent.',
 'Die Kamera dient nur zur Lichtmessung. Es wird kein Bild gespeichert oder gesendet.',
 'La cámara solo sirve para medir la luz. No se guarda ni se envía ninguna imagen.',
 'La fotocamera serve solo a misurare la luce. Nessuna immagine viene salvata o inviata.',
 'カメラは光の測定だけに使います。画像の保存や送信は行いません。'],'La caméra sert uniquement à mesurer la lumière. Aucune image n\'est enregistrée ni envoyée.')])
print(len(rows))
