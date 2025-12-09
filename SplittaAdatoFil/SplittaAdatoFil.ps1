param(
    [string]$InputFile,
    [string]$OutputFile,
    [switch]$Y
)


try {
    if (!(Test-Path $InputFile)) {
        throw "Indatafilen finns inte: $InputFile"
    }

    $reader = [System.IO.StreamReader]::new($InputFile, [Text.Encoding]::GetEncoding(1252))
    $writer = [System.IO.StreamWriter]::new($OutputFile, $false, [Text.Encoding]::GetEncoding(1252))

    $header = $reader.ReadLine()
    if (-not $header) { throw "Indatafilen är tom!" }

    $writer.WriteLine($header)

    $line = $reader.ReadLine()
    while ($line) {

        $first, $rest = $line -split "#", 2
        $fields = if ($rest) { @($first) + ($rest -split "(?=#)") } else { @($first) }

        $recordType = $fields[0].Trim().ToLower()

        switch ($recordType) {
            "organisation" { $exclude = @(5..12) }
            "ansvarig" { $exclude = @(2, 7, 8) }
            "orgperson" { $exclude = @(4..11) + (13..24) + (26..35) }
            "orgsjukfrånvaro" { $exclude = @(5, 6, 8) }
            default { $exclude = @() }
        }

        $newFields = @()
        for ($j = 0; $j -lt $fields.Count; $j++) {
            if ($j -eq 0) {
                $newFields += $fields[$j]
            }
            else {
                if ($exclude -contains $j) {
                    $newFields += "#"
                }
                else {
                    $value = $fields[$j]
                    if ($value -notmatch "^#") { $value = "#$value" }
                    $newFields += $value
                }
            }
        }

        $writer.WriteLine(($newFields -join ""))

        $line = $reader.ReadLine()
    }

    $reader.Close()
    $writer.Close()

    if ($Y) {
        Remove-Item $InputFile -Force
        return "Filen är behandlad, sparad och originalfilen har raderats."
    }
    else {
        return "Filen är behandlad och sparad till $OutputFile"
    }
}
catch {
    return "Fel: $($_.Exception.Message)"
}
