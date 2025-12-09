Add-Type -AssemblyName PresentationFramework

# Ladda XAML
[xml]$xaml = Get-Content ".\SplittaAdatoFilUI.xaml"
$reader = (New-Object System.Xml.XmlNodeReader $xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

# Hämta kontroller
$TextInput = $window.FindName("TextInput")
$TextOutput = $window.FindName("TextOutput")
$ButtonBrowse = $window.FindName("ButtonBrowse")
$ButtonProcess = $window.FindName("ButtonProcess")
$StatusBox = $window.FindName("StatusBox")

# Spara fullständig sökväg separat
$script:selectedFullPath = ""

# Event: Bläddra-knapp
$ButtonBrowse.Add_Click({
        $ofd = New-Object Microsoft.Win32.OpenFileDialog
        $ofd.InitialDirectory = [Environment]::GetFolderPath("MyDocuments")
        $ofd.Filter = "Textfiler (*.txt)|*.txt|Alla filer (*.*)|*.*"
        $ofd.Title = "Välj indatafil"

        if ($ofd.ShowDialog() -eq $true) {
            # Här sparas fullständig sökväg
            $script:selectedFullPath = $ofd.FileName
            # Endast filnamn visas
            $TextInput.Text = [System.IO.Path]::GetFileName($script:selectedFullPath)
            $StatusBox.Text = "Vald fil: $($TextInput.Text)"
        }
    })

# Event: Bearbeta-knapp
$ButtonProcess.Add_Click({
        try {
            # Kontrollera att fil har valts
            if ([string]::IsNullOrEmpty($script:selectedFullPath) -or !(Test-Path $script:selectedFullPath)) {
                $StatusBox.Text = "Välj en indatafil först!"
                return
            }
            
            #Fast output mapp
            $dir = "D:\Share\PrimaP\PP\Export\Adato"
            
            # Skapa outputfilens namn automatiskt
            $basename = [System.IO.Path]::GetFileNameWithoutExtension($script:selectedFullPath)
            $ext = [System.IO.Path]::GetExtension($script:selectedFullPath)

            $outfile = Join-Path $dir "$basename-bearbetad$ext"

            # Visa det i UI
            $TextOutput.Text = $outfile

            # Kör logik-scriptet med fullständig sökväg
            $result = & .\SplittaAdatoFil.ps1 -InputFile $script:selectedFullPath -OutputFile $outfile
            $StatusBox.Text = $result
        }
        catch {
            $StatusBox.Text = "Fel: $($_.Exception.Message)"
        }
    })

# Visa fönstret
$window.ShowDialog() | Out-Null

