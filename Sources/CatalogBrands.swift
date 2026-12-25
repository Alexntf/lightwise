import Foundation

/// Leica, Voigtländer, Rollei et les autres boîtiers à monture M.
extension Catalog {
    static let leica: [CameraBody] = [
        slr("Leica M1", "M1", "Leica M", .whole(1), 1000, toCheck: true),
        slr("Leica M2", "M2", "Leica M", .whole(1), 1000, toCheck: true),
        slr("Leica M3", "M3", "Leica M", .whole(1), 1000),
        slr("Leica M3 premières séries (1/50, 1/100)", "M3", "Leica M", .whole(1), 1000, vintage: true),
        slr("Leica M4", "M4", "Leica M", .whole(1), 1000),
        slr("Leica M4-2", "M4-2", "Leica M", .whole(1), 1000, toCheck: true),
        slr("Leica M4-P", "M4-P", "Leica M", .whole(1), 1000, toCheck: true),
        slr("Leica M5", "M5", "Leica M", .fraction(2), 1000),
        slr("Leica M6", "M6", "Leica M", .whole(1), 1000),
        slr("Leica M7", "M7", "Leica M", .whole(1), 1000),
        slr("Leica MP", "MP", "Leica M", .whole(1), 1000),
        slr("Leica M-A", "M-A", "Leica M", .whole(1), 1000),
        slr("Leica CL", "CL", "Leica M", .fraction(2), 1000),
        slr("Leica Leicaflex", "Flex", "Leica R", .whole(1), 2000),
        slr("Leica Leicaflex SL / SL2", "SL", "Leica R", .whole(1), 2000, toCheck: true),
        slr("Leica R3", "R3", "Leica R", .whole(4), 1000, toCheck: true),
        slr("Leica R4", "R4", "Leica R", .whole(1), 1000, toCheck: true),
        slr("Leica R5", "R5", "Leica R", .whole(1), 2000, toCheck: true),
        slr("Leica R6", "R6", "Leica R", .whole(1), 1000, toCheck: true),
        slr("Leica R6.2", "R6.2", "Leica R", .whole(1), 2000, toCheck: true),
        slr("Leica R7", "R7", "Leica R", .whole(1), 2000, toCheck: true),
        slr("Leica R8 / R9", "R8", "Leica R", .whole(16), 8000),
    ]

    static let voigtlander: [CameraBody] = [
        slr("Voigtländer Bessa T", "Bessa T", "Leica M", .whole(1), 2000),
        slr("Voigtländer Bessa R2A / R2M", "Bessa R2", "Leica M", .whole(1), 2000),
        slr("Voigtländer Bessa R3A / R3M", "Bessa R3", "Leica M", .whole(1), 2000),
        slr("Voigtländer Bessa R4A / R4M", "Bessa R4", "Leica M", .whole(1), 2000),
    ]

    static let otherM: [CameraBody] = [
        slr("Zeiss Ikon ZM", "ZM", "Leica M", .whole(1), 2000),
        slr("Konica Hexar RF", "Hexar", "Leica M", .whole(1), 4000),
        slr("Minolta CLE", "CLE", "Leica M", .whole(1), 1000, toCheck: true),
    ]

    static let rollei: [CameraBody] = [
        fixed("Rolleiflex Original / Standard f/3,8", "Rflex", 75, 3.8, 22, .whole(1), 300, .f66, vintage: true, toCheck: true),
        fixed("Rolleiflex Automat f/3,5", "Automat", 75, 3.5, 22, .whole(1), 500, .f66, vintage: true, toCheck: true),
        fixed("Rolleiflex 3.5 C / E", "3.5E", 75, 3.5, 22, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleiflex 3.5 F", "3.5F", 75, 3.5, 22, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleiflex T", "Rflex T", 75, 3.5, 22, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleiflex 2.8 A / B / C", "2.8C", 80, 2.8, 22, .whole(1), 500, .f66, vintage: true, toCheck: true),
        fixed("Rolleiflex 2.8 D / E", "2.8E", 80, 2.8, 22, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleiflex 2.8 F", "2.8F", 80, 2.8, 22, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleiflex 2.8 GX / FX", "2.8GX", 80, 2.8, 22, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleiflex Tele", "Tele", 135, 4, 32, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleiflex Wide", "Wide", 55, 4, 22, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleiflex 4×4 (Baby grise)", "4×4", 60, 3.5, 22, .whole(1), 500, .f44, toCheck: true),
        fixed("Rolleicord I f/4,5", "Rcord", 75, 4.5, 22, .whole(1), 300, .f66, vintage: true, toCheck: true),
        fixed("Rolleicord II f/3,5 (1/300)", "Rcord", 75, 3.5, 22, .whole(1), 300, .f66, vintage: true, toCheck: true),
        fixed("Rolleicord IId / IIe / III", "Rcord", 75, 3.5, 22, .whole(1), 500, .f66, vintage: true, toCheck: true),
        fixed("Rolleicord IV / V", "Rcord", 75, 3.5, 22, .whole(1), 500, .f66, vintage: true, toCheck: true),
        fixed("Rolleicord Va", "Rcord", 75, 3.5, 22, .whole(1), 500, .f66, toCheck: true),
        fixed("Rolleicord Vb", "Vb", 75, 3.5, 22, .whole(1), 500, .f66),
        fixed("Rollei Magic II", "Magic", 75, 3.5, 22, .fraction(30), 500, .f66, toCheck: true),
        fixed("Rollei 35 / 35 T", "R35", 40, 3.5, 22, .fraction(2), 500, .full, toCheck: true),
        fixed("Rollei 35 S", "35 S", 40, 2.8, 22, .fraction(2), 500, .full),
        fixed("Rollei 35 SE", "35 SE", 40, 2.8, 22, .fraction(2), 500, .full),
        fixed("Rollei 35 TE", "35 TE", 40, 3.5, 22, .fraction(2), 500, .full, toCheck: true),
        fixed("Rollei B 35 / C 35", "B35", 40, 3.5, 22, .fraction(30), 500, .full),
        fixed("Rollei 35 LED", "35 LED", 40, 3.5, 16, .fraction(30), 500, .full, toCheck: true),
        slr("Rollei 35 RF", "35 RF", "Leica M", .whole(1), 2000),
        slr("Rolleiflex SL35", "SL35", "Rollei QBM", .whole(1), 1000),
        slr("Rolleiflex SL350", "SL350", "Rollei QBM", .whole(1), 1000, toCheck: true),
        slr("Rolleiflex SL35 M", "SL35M", "Rollei QBM", .fraction(2), 1000),
        slr("Rolleiflex SL35 ME", "SL35ME", "Rollei QBM", .fraction(30), 1000),
        slr("Rolleiflex SL35 E", "SL35E", "Rollei QBM", .whole(16), 1000),
        slr("Rolleiflex SL2000 F", "SL2000", "Rollei QBM", .whole(16), 1000),
        slr("Rolleiflex SL3003", "SL3003", "Rollei QBM", .whole(16), 1000, toCheck: true),
        slr("Rolleiflex SL66", "SL66", "Rollei SL66", .whole(1), 1000, .f66),
        slr("Rolleiflex SLX", "SLX", "Rollei 6000", .whole(30), 500, .f66),
        slr("Rolleiflex 6002 / 6006", "6006", "Rollei 6000", .whole(30), 500, .f66, toCheck: true),
        slr("Rolleiflex 6003 / 6008", "6008", "Rollei 6000", .whole(30), 1000, .f66, toCheck: true),
    ]
}
