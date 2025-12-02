param(
    [string]$InputFile,
    [string]$OutputFile
)

try {
    if (!(Test-Path $InputFile)) {
        throw "Indatafilen finns inte: $InputFile"
    }

    $lines = Get-Content $InputFile -Encoding ANSI
    if ($lines.Count -eq 0) { throw "Indatafilen är tom!" }

    $header = $lines[0]
    $outputLines = @()
    $outputLines += $header

    for ($i = 1; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        $first, $rest = $line -split "#", 2
        $fields = if ($rest) { @($first) + ($rest -split "(?=#)") } else { @($first) }

        $recordType = $fields[0].Trim().ToLower()

        switch ($recordType) {
            "organisation"    { $exclude = @(5..12) }
            "ansvarig"        { $exclude = @(2, 7, 8) }
            "orgperson"       { $exclude = @(4..11) + (13..24) + (26..35) }
            "orgsjukfrånvaro" { $exclude = @(5, 6, 8) }
            "elev"            { $exclude = @(4) }
            default           { $exclude = @() }
        }

        # Skapa ny rad, exkluderade fält får tomt värde men hashtag behålls
        $newFields = @()
        for ($j = 0; $j -lt $fields.Count; $j++) {
            if ($j -eq 0) {
                # Första fältet (utan #)
                $newFields += $fields[$j]
            }
            else {
                if ($exclude -contains $j) {
                    # Exkluderat fält → tomt men hashtag behålls
                    $newFields += "#"
                }
                else {
                    # Inkluderat fält → behåll fältet. Om det saknar ledande #, lägg till en.
                    $value = $fields[$j]
                    if ($value -notmatch "^#") {
                        $value = "#$value"
                    }
                    $newFields += $value
                }
            }
        }

        $outputLines += ($newFields -join "")
    }

    $outputLines | Set-Content $OutputFile -Encoding ANSI
    return "Filen är behandlad och sparad till $OutputFile"
}
catch {
    return "Fel: $($_.Exception.Message)"
}