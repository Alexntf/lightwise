<!-- ste-lint: off -->
# Réciprocité : vérification des 31 films (2026-12-25)

Temps calculés avec l'algorithme de Film.swift (log-log, dernière pente prolongée). Écarts en diaphs = log2(temps/temps).

## Tableau

| Film | Actuel | Proposé | 2 s | 10 s | 30 s | 60 s | Preuve | Source | Domaine |
|---|---|---|---|---|---|---|---|---|---|
| Portra/Ektacolor 160 | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé | K1, K2, T2, T3 | fabricant : ≤ 1 s |
| Portra/Ektacolor 400 | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé | K1, K2, T2, T3 | ≤ 1 s |
| Portra/Ektacolor 800 | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé, le plus douteux | K3, K2, T2 | ≤ 1 s |
| Ektar 100 | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé | K4, T2, T4 | ≤ 1 s |
| Gold 200 | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé | K5 | ≤ 1 s |
| UltraMax 400 | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé | K6 | ≤ 1 s |
| ColorPlus 200, ProImage 100, Kodacolor 100, Kodacolor 200 | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé, aucune fiche lue | - | aucun |
| Ektachrome E100 | 1-1, 10-10, 100-150 est. | inchangé | 2 | 10 | 36 | 82 | fabricant ≤ 10 s, estimé au-delà | K7 | ≤ 10 s ; filtre à 120 s |
| Tri-X 400 | 1-2, 10-50, 100-1200 | inchangé (à trancher) | 5,3 | 50 | 228 | 593 | fabricant, contredit par une mesure | K8, T1 | 1-100 s |
| T-Max 100 | 1-1,26, 10-15, 100-200 | inchangé | 2,7 | 15 | 52 | 113 | fabricant + mesure concordante | K9, T1 | 1-100 s |
| T-Max 400 | 1-1, 10-12,6, 100-300 | inchangé | 2,1 | 12,6 | 57 | 148 | fabricant | K10 | 1-100 s |
| T-Max P3200 | 1-1, 10-15, 100-400 | inchangé | 2,3 | 15 | 72 | 193 | fabricant, documents de 2002 et 2007 | K2, K11, K12 | 1-100 s ; fiche 2018 : ≤ 1 s |
| CineStill 50D, 400D | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé | K13 (50D) | ≤ 1 s |
| CineStill 800T | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé, 1 point Kodak sur la 500T | K14 | ≈ 10 s |
| CineStill BwXX | 1,3 est. | inchangé | 2,5 | 20 | 83 | 205 | estimé | K15 | ≤ 1 s |
| Pan F Plus | 1,33 est. | 1,33, fabricant | 2,5 | 21 | 92 | 232 | fabricant | H1 | > 1 s, sans borne écrite |
| FP4 Plus | 1,26 | inchangé | 2,4 | 18 | 73 | 174 | fabricant | H1, H2 | idem |
| HP5 Plus | 1,31 | inchangé | 2,5 | 20 | 86 | 213 | fabricant | H1, H3 | idem |
| Delta 100 | 1,26 | inchangé | 2,4 | 18 | 73 | 174 | fabricant | H1, H4 | idem |
| Delta 400 | 1,41 | inchangé | 2,7 | 26 | 121 | 321 | fabricant | H1, H5 | idem |
| Delta 3200 | 1,33 est. | 1,33, fabricant | 2,5 | 21 | 92 | 232 | fabricant | H1 | idem |
| XP2 Super | 1,31 est. | 1,31, fabricant | 2,5 | 20 | 86 | 213 | fabricant | H1, H6 | idem |
| SFX 200 | 1,43 est. | 1,43, fabricant | 2,7 | 27 | 130 | 349 | fabricant | H1 | idem |
| Ortho Plus | 1,25 est. | 1,25, fabricant | 2,4 | 18 | 70 | 167 | fabricant | H7 | idem |
| Kentmere 100 | 1,26 est. | 1,26, fabricant | 2,4 | 18 | 73 | 174 | fabricant | H1, H8 | idem |
| **Kentmere 200** | 1,30 est. | **1,26, fabricant** | 2,4 | 18 | 73 | 174 | fabricant | H9 | idem |
| Kentmere 400 | 1,30 est. | 1,30, fabricant | 2,5 | 20 | 83 | 205 | fabricant | H1, H10 | idem |

## Citations

- K1 Portra 400, E-4050, https://kodakprofessional.com/sites/default/files/2025-07/e4050.pdf : "No filter correction or exposure compensation is required for PORTRA 400 Film for exposures from 1/10,000 second to 1 second. For critical applications with longer exposure times, make tests under your conditions." Même texte dans E-4051 (Portra 160), https://imaging.kodakalaris.com/sites/default/files/files/resources/e4051_Portra_160.pdf
- K2 E-31, juillet 2002, copie du revendeur Cyberphoto, https://cyberphoto.se/storage/C0254BB2DFD47BB7DDA9286256ACEF3E997E98C198A401C96283EB306112A972/b21c65bff8d846ad9d061cd1bcbf6adb/pdf/media/c160c5da59fe4ecea361a56f50c24052/Kodak_Reciprocity.pdf . Lu en image, tableaux 7 et 8. Portra 160NC/VC, 400NC/VC/UC et Royal Gold : "None/No filter" jusqu'à 10 s, "NR" à 100 s. Portra 800 et MAX 400 : "None" jusqu'à 1 s, "NR" à 10 et 100 s. Portra 100T : "1/1,000 to 5 sec - None/No filter ; +1/3 stop at 10 sec ; +2/3 stop at 30 sec ; + 1 stop at 60 sec ; +1 1/3 stops at 120 sec". Tableau 1, "for Most Black-and-White Films" : 1 s, 2 s, -10 % ; 10 s, 50 s, -20 % ; 100 s, 1200 s, -30 %. Tableau 3, P3200 : 1 s None ; 10 s +2/3, 15 s ; 100 s +2, 400 s. "Extending the exposure time will result in more speed loss, contrast change, and color shift."
- K3 Portra 800, E-4040, https://cdn.shopify.com/s/files/1/0339/5113/files/e4040_portra_800.pdf : "for exposures from 1/10,000 second to 1 second", puis "make tests".
- K4 Ektar 100, E-4046, https://kodakprofessional.com/sites/default/files/2025-07/e4046.pdf : même phrase.
- K5 Gold 200, E-7022 (06-23), https://kodakprofessional.com/sites/default/files/wysiwyg/pro/resources/E7022%20Gold%20tech%20sheet.pdf : "You do not need to make any exposure or filter adjustments for exposure times of 1/10,000 second to 1 second. For critical applications with longer exposure times, make tests under your conditions."
- K6 UltraMax 400, E-7023, https://kodakprofessional.com/sites/default/files/wysiwyg/pro/resources/E7023_max_400.pdf : "Exposures longer than 1 second may require compensation and filtration."
- K7 E100, E-4000 (08-2018), https://cdn.shopify.com/s/files/1/0339/5113/files/e4000_ektachrome_100.pdf : "No filter correction or exposure compensation is required for exposure times from 1/10,000 to 10 seconds. At exposure times of 120 seconds, add CC10R filtration. Note: This information applies only when the films are exposed to daylight."
- K8 Tri-X 320 et 400, F-4017 (10-2021), https://kodakprofessional.com/sites/default/files/wysiwyg/film/f4017_trix_320400.pdf : 1 s, +1 stop ou 2 s, -10 % ; 10 s, +2 stops ou 50 s, -20 % ; 100 s, +3 stops ou 1200 s, -30 %.
- K9 T-Max 100, F-4016, https://imaging.kodakalaris.com/sites/default/files/files/resources/f4016_TMax_100.pdf : 1 s, +1/3 "Change Aperture" ; 10 s, +1/2 ou 15 s ; 100 s, +1 ou 200 s. "No need for contrast adjustment or special processing."
- K10 T-Max 400, F-4043 (02-2016), https://imaging.kodakalaris.com/sites/default/files/files/resources/f4043_TMax_400.pdf : 1 s None ; 10 s, +1/3 "Change Aperture" ; 100 s, +1 1/2 ou 300 s.
- K11 F-4016 (10-2007), https://www.macodirect.de/media/pdf/56/88/e2/KTM104_Datenblatt_e.pdf , P3200 : 1 s +1/3 "Change Aperture" ; 10 s +2/3 ou 15 s ; 100 s +2 ou 400 s.
- K12 P3200, F-4001 (03-2018), https://www.macodirect.de/media/pdf/a3/fa/19/KTM3211_Datenblatt_e.pdf : tableau arrêté à 1 s ("None").
- K13 Vision3 50D, https://www.kodak.com/content/pdfs/motion/KODAK-VISION3-50D-5203-7203-brochure.pdf : "No filter corrections or exposure adjustments for exposure times from 1/1000 of a second to 1 second." Même limite pour la 250D : https://www.kodak.com/content/products-brochures/Film/VISION3-250D-Technical-Data-EN.pdf
- K14 Vision3 500T, https://www.kodak.com/content/products-brochures/motion-picture/KODAK-VISION3-500T-5219-7219-brochure.pdf : "In the 10-second range, increase exposure 1 stop and use a KODAK WRATTEN 2 Color Compensating Filter CC10R."
- K15 Double-X 5222, https://www.kodak.com/content/products-brochures/Film/DOUBLEX-Technical-Data-EN.pdf : "You do not need to make any filter corrections or exposure adjustments for exposure times from 1/10,000 of a second to 1 second."
- H1 HARMAN, "Film Reciprocity Failure Compensation", août 2017, https://ilfordphoto.com.cn/wp-content/uploads/2022/01/Reciprocity-Failure-Compensation.pdf : "SFX 1.43 ; Pan F+ 1.33 ; D100 1.26 ; D400 1.41 ; D3200 1.33 ; FP4+ 1.26 ; HP5+ 1.31 ; XP2 1.31 ; K100 1.26 ; K400 1.30". "Exposure times of one second or less will not require any compensation." "Tc = 10 exp 1.31 = 20.4 seconds". "For very long exposures at very low light levels [...] some trial and error may be required." "pulling the development may be required".
- H2 FP4 https://s3-ap-southeast-2.amazonaws.com/files.imagescience.com.au/Data-Sheets/Ilford-Data-Sheets/Ilford_FP4_Plus_35mm_Black_and_White_Film_Technical_Data-Sheet.pdf : "Ta = Tm1.26"
- H3 HP5 (11-2018) https://cdn.shopify.com/s/files/1/0339/5113/files/HP5_technical_data_sheet_Nov._18.pdf : "Ta = Tm1.31"
- H4 Delta 100 https://photoscapes.com/wp-content/uploads/2026/07/ilford-delta.pdf : "Ta = Tm1.26"
- H5 Delta 400 https://www.cyberphoto.se/storage/F89FD904E9701369A7D0B726471205F0C1B5F27A5CBBFB76E1E46AA081D40A50/b0387f6308bf4e579d5ab66a02d03bb5/pdf/media/748555c8a9774b0f814e6c1594f61ac7/Delta_exponering.pdf : "Ta = Tm1.41"
- H6 XP2 https://cdn.shopify.com/s/files/1/0339/5113/files/XP2_Super_technical_data_sheet_Nov.18_1.pdf : "Ta = Tm1.31"
- H7 Ortho Plus https://cdn.shopify.com/s/files/1/0339/5113/files/ORTHO_PLUS_technical_data_sheet.pdf : "Ta = Tm1.25"
- H8 Kentmere 100 https://photoscapes.com/wp-content/uploads/2026/08/kentmere-100-datasheet.pdf : "Ta = Tm1.26"
- H9 Kentmere 200 (03-2025) https://firstcall-photographic.co.uk/cdn/shop/files/Kentmere_Pan_200_B_W_Film_Data_Sheet.pdf : "The graph is based on the formulae Ta = Tm 1.26"
- H10 Kentmere 400 https://cdn.shopify.com/s/files/1/0561/2185/2101/files/KENTMERE_PAN_400_technical_data_sheet.pdf : "Ta = Tm1.30"
- T1 Howard Bond, Photo Techniques, juillet-août 2003, https://www.willwilson.com/articles/0403Bond_Reciprocity2.pdf . Plan-films 4x5, gamme de densité, environ 300 feuilles. "I found it necessary to give the new Tri-X 1 1/2, 17, or 311 seconds (5:11) but no need for reduced development." Indiqué 10 s / 60 s : Tri-X 17 / 180 ; HP5+ 14 / 156 ; Delta 100 12 / 93 ; T-Max 400 13 / 104 ; T-Max 100 13 / 107.
- T2 Skokovic, Emulsive, 2017, https://emulsive.org/articles/long-exposure-film-tests-part-three-kodak-professional-ektar-100-portra-160-portra-400-portra-800-and-fujifilm-pro-400h-by-toni-skokovic . Jugé à l'oeil, une seule série par film au crépuscule : Ektar 2x (mesuré 2 s), Portra 160 3x (2 s), Portra 800 5x (8 s), Portra 400 2x (30 s ; l'article écrit "Portra 800" dans ce paragraphe).
- T3 Sachs, Flickr, 2013, https://www.flickr.com/groups/477426@N23/discuss/72157635197694957/ : "y = 0.5167 * ln(x) - 0.2" ; "I got a table of data points from someone else who got them from someone else [...] I don't have a densitometer". Donne 20 / 88 / 226 s à 10 / 30 / 60 s.
- T4 Sawyer, 2011, https://dreuxsawyer.wordpress.com/2011/12/19/reciprocity-failure/ , Ektar, sans méthode ni origine : "16 sec = 20 sec 32 sec = 40 sec 64 sec = 115 sec".
- Synthèse indépendante sur la question (aucun essai) : https://github.com/laoist/lightmeat/blob/main/docs/research/reciprocity-accuracy.md

## Dérive de couleur

- Négatifs Kodak (Portra, Ektar, Gold) : pas de filtre jusqu'à 1 s ; au-delà, "make tests" (K1, K3, K4, K5). UltraMax : "may require compensation and filtration" au-delà de 1 s (K6).
- E100 : pas de filtre jusqu'à 10 s ; CC10R à 120 s, en lumière du jour (K7).
- 800T, via la 500T : CC10R vers 10 s, avec +1 diaph (K14).
- 50D : pas de filtre jusqu'à 1 s, rien au-delà (K13). 400D : aucune donnée.
- ColorPlus, ProImage, Kodacolor : aucune fiche lue.
