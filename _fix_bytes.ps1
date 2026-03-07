# Binary byte-level replacement of double-encoded UTF-8 sequences
# Replaces corrupted multi-byte sequences with correct UTF-8 bytes

function Replace-Bytes {
    param([byte[]]$data, [byte[]]$search, [byte[]]$replace)
    $result = [System.Collections.Generic.List[byte]]::new($data.Length)
    $i = 0
    $count = 0
    while ($i -lt $data.Length) {
        $match = $true
        if ($i -le $data.Length - $search.Length) {
            for ($k = 0; $k -lt $search.Length; $k++) {
                if ($data[$i + $k] -ne $search[$k]) { $match = $false; break }
            }
        } else { $match = $false }

        if ($match) {
            foreach ($b in $replace) { $result.Add($b) }
            $i += $search.Length
            $count++
        } else {
            $result.Add($data[$i])
            $i++
        }
    }
    return $result.ToArray(), $count
}

$dir = "c:\Users\conta\OneDrive\Bureau\LA CHAPELLE SUR ERDRE\OSTEL-LA-CHAPELLE-SUR-ERDRE"

# Double-encoded UTF-8 patterns → correct UTF-8 bytes
# é: UTF-8 C3 A9  →  mis-read as Win1252 (Ã=C3, ©=A9) → re-encoded UTF-8: C3 83 C2 A9
$fixes = @(
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xA9); good = [byte[]](0xC3,0xA9) }   # é
    @{ bad = [byte[]](0xC3,0x83,0xE2,0x80,0xB0); good = [byte[]](0xC3,0x89) }  # É (‰=U+2030=E2 80 B0 in Win1252)
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xA8); good = [byte[]](0xC3,0xA8) }   # è
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xA0); good = [byte[]](0xC3,0xA0) }   # à
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xA7); good = [byte[]](0xC3,0xA7) }   # ç
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xAA); good = [byte[]](0xC3,0xAA) }   # ê
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xBB); good = [byte[]](0xC3,0xBB) }   # û
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xA2); good = [byte[]](0xC3,0xA2) }   # â
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xB4); good = [byte[]](0xC3,0xB4) }   # ô
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xAF); good = [byte[]](0xC3,0xAF) }   # ï
    @{ bad = [byte[]](0xC3,0x83,0xC2,0xB9); good = [byte[]](0xC3,0xB9) }   # ù
)

$files = @("index.html","cabinet.html","consultation.html","pour-qui.html","urgence.html","domicile.html","contact.html")

foreach ($file in $files) {
    $path = Join-Path $dir $file
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $total = 0
    foreach ($fix in $fixes) {
        $result = Replace-Bytes -data $bytes -search $fix.bad -replace $fix.good
        $bytes = $result[0]
        $total += $result[1]
    }
    [System.IO.File]::WriteAllBytes($path, $bytes)
    Write-Host "$file : $total replacements"
}
Write-Host "Done."
