$bytes = [System.IO.File]::ReadAllBytes("c:\Users\conta\OneDrive\Bureau\LA CHAPELLE SUR ERDRE\OSTEL-LA-CHAPELLE-SUR-ERDRE\index.html")

# Count occurrences of C3 83 C2 A9 (double-encoded é)
$count_bad_e = 0
for ($i = 0; $i -lt $bytes.Length - 3; $i++) {
    if ($bytes[$i] -eq 0xC3 -and $bytes[$i+1] -eq 0x83 -and $bytes[$i+2] -eq 0xC2 -and $bytes[$i+3] -eq 0xA9) {
        $count_bad_e++
    }
}
Write-Host "Double-encoded e (C3 83 C2 A9): $count_bad_e occurrences"

# Count occurrences of correct é (C3 A9)
$count_good_e = 0
for ($i = 0; $i -lt $bytes.Length - 1; $i++) {
    if ($bytes[$i] -eq 0xC3 -and $bytes[$i+1] -eq 0xA9) {
        $count_good_e++
    }
}
Write-Host "Correct e (C3 A9): $count_good_e occurrences"

# Check bytes at position of bandeau - find 'biodynamique' keyword bytes (62 69 6F)
$band_pos = -1
for ($i = 0; $i -lt $bytes.Length - 3; $i++) {
    if ($bytes[$i] -eq 0x62 -and $bytes[$i+1] -eq 0x69 -and $bytes[$i+2] -eq 0x6F -and $bytes[$i+3] -eq 0x64) {
        $band_pos = $i
        break
    }
}
if ($band_pos -ge 0) {
    Write-Host "Found 'biod' at pos $band_pos"
    # Go back to find 'Ost' before this
    for ($j = $band_pos; $j -gt $band_pos - 200; $j--) {
        if ($bytes[$j] -eq 0x4F -and $bytes[$j+1] -eq 0x73 -and $bytes[$j+2] -eq 0x74) {
            $hex = ($bytes[$j..($j+14)] | ForEach-Object { '{0:X2}' -f $_ }) -join ' '
            Write-Host "Bandeau Ost bytes at $j : $hex"
            break
        }
    }
}
