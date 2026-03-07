$dir = "c:\Users\conta\OneDrive\Bureau\LA CHAPELLE SUR ERDRE\OSTEL-LA-CHAPELLE-SUR-ERDRE"
$enc = [System.Text.UTF8Encoding]::new($false)

# Corrupted sequences: UTF-8 bytes were mis-read as Windows-1252 then re-encoded
# é (U+00E9, UTF-8 C3 A9) → read as Win1252 → Ã (C3) + © (A9=U+00A9) → re-encoded
$bad_e  = "" + [char]0x00C3 + [char]0x00A9   # Ã©  should be é
# É (U+00C9, UTF-8 C3 89) → read as Win1252 → Ã (C3) + ‰ (89=U+2030) → re-encoded
$bad_E  = "" + [char]0x00C3 + [char]0x2030   # Ã‰  should be É
# è (U+00E8, UTF-8 C3 A8) → Ã + ¨ (A8=U+00A8)
$bad_e2 = "" + [char]0x00C3 + [char]0x00A8   # Ã¨  should be è
# à (U+00E0, UTF-8 C3 A0) → Ã + NBSP (A0=U+00A0)
$bad_a  = "" + [char]0x00C3 + [char]0x00A0   # Ã[NBSP] should be à

$good_e  = "" + [char]0x00E9
$good_E  = "" + [char]0x00C9
$good_e2 = "" + [char]0x00E8
$good_a  = "" + [char]0x00E0

$files = @("index.html","cabinet.html","consultation.html","pour-qui.html","urgence.html","domicile.html","contact.html")

foreach ($file in $files) {
    $path = Join-Path $dir $file
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $content = $enc.GetString($bytes)
    if ($content.StartsWith([char]0xFEFF)) { $content = $content.Substring(1) }

    $orig = $content
    $content = $content.Replace($bad_e,  $good_e)
    $content = $content.Replace($bad_E,  $good_E)
    $content = $content.Replace($bad_e2, $good_e2)
    $content = $content.Replace($bad_a,  $good_a)

    [System.IO.File]::WriteAllBytes($path, $enc.GetBytes($content))
    $n = ($orig.Length - $content.Length)
    Write-Host "$file fixed ($n chars removed)"
}
Write-Host "Done."
