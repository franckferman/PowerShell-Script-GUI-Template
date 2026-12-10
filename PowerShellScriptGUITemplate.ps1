<#
PowerShell Script GUI Template

A ready-to-use template for building interactive PowerShell GUI
applications with Windows Forms.

Author  : Franck FERMAN
Version : 2.0.0
License : MIT
GitHub  : https://github.com/franckferman/PowerShell-Script-GUI-Template

.PARAMETER Help
Print usage and exit. -h, --help, /? and help do the same.

.EXAMPLE
PS > Set-ExecutionPolicy -ExecutionPolicy Unrestricted -Scope Process
PS > .\PowerShellScriptGUITemplate.ps1
#>

[CmdletBinding(PositionalBinding = $false)]
param(
    [Alias('h')]
    [switch]$Help,

    # Whatever PowerShell could not bind: --help, /?, help, or a mistake.
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Unknown
)


$host.ui.RawUI.WindowTitle = "PowerShell GUI Template - Franck FERMAN"


# Check if the current user has administrator rights.
function Test-AdminRights {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object System.Security.Principal.WindowsPrincipal($identity)
    $principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
}


# Pause until the user presses Enter.
function Wait-ForUser {
    [CmdletBinding()]
    param([string]$Message = 'Press enter to continue...')

    Read-Host $Message
}


# Set working directory and assets path.
function Set-LocationPaths {
    [CmdletBinding()]
    param(
        [string]$BasePath = (Get-Location).Path,
        [string]$ImagesPath = "assets\img"
    )

    $script:WorkingPath = $BasePath
    $script:ImagesPath = Join-Path -Path $script:WorkingPath -ChildPath $ImagesPath

    if (-not (Test-Path -Path $script:ImagesPath)) {
        Write-Warning "Images path not found: $script:ImagesPath"
    }
}


# Create a Windows Form with the given properties.
function New-Form {
    [CmdletBinding()]
    param(
        [ValidateNotNullOrEmpty()]
        [string]$FormTitle,

        [ValidateNotNull()]
        [System.Drawing.Size]$FormSize,

        [string]$IconPath,
        [string]$BackgroundImagePath,
        [System.Drawing.Size]$MaximumSize,
        [System.Drawing.Size]$MinimumSize,

        [ValidateSet("CenterScreen", "Manual", "CenterParent", "WindowsDefaultLocation", "WindowsDefaultBounds")]
        [string]$StartPosition = "CenterScreen",

        [bool]$Topmost = $True
    )

    $form = New-Object System.Windows.Forms.Form
    $form.Text = $FormTitle
    $form.Size = $FormSize
    $form.MaximumSize = $MaximumSize
    $form.MinimumSize = $MinimumSize
    $form.StartPosition = $StartPosition
    $form.Topmost = $Topmost

    if ($IconPath) {
        $form.Icon = New-Object System.Drawing.Icon ($IconPath)
    }

    if ($BackgroundImagePath) {
        $form.BackgroundImage = [System.Drawing.Image]::FromFile($BackgroundImagePath)
        $form.BackgroundImageLayout = "Center"
    }

    return $form
}


# Create a button and add it to the parent form.
function New-Button {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.Windows.Forms.Form]$ParentForm,

        [Parameter(Mandatory = $true)]
        [System.Drawing.Size]$Location,

        [Parameter(Mandatory = $true)]
        [System.Drawing.Size]$Size,

        [string]$Text = "",
        [string]$BackgroundImagePath,
        [scriptblock]$OnClickAction
    )

    $button = New-Object System.Windows.Forms.Button
    $button.Location = $Location
    $button.Size = $Size
    $button.Text = $Text

    if ($BackgroundImagePath -and (Test-Path -Path $BackgroundImagePath)) {
        $button.BackgroundImage = [System.Drawing.Image]::FromFile($BackgroundImagePath)
        $button.BackgroundImageLayout = "Center"
    } elseif ($BackgroundImagePath) {
        Write-Warning "Background image path does not exist: $BackgroundImagePath"
    }

    if ($OnClickAction) {
        $button.Add_Click($OnClickAction)
    }

    $ParentForm.Controls.Add($button)
    return $button
}


function Show-Help {
    param()

    $helpText = @"
PowerShell Script GUI Template
Franck FERMAN - contact@franckferman.fr

  A ready-to-use template for building interactive PowerShell
  GUI applications with Windows Forms.

Usage:
  .\PowerShellScriptGUITemplate.ps1            launch the GUI
  .\PowerShellScriptGUITemplate.ps1 -Help      this text

  The script needs an elevated prompt (Run as administrator).
  Set the execution policy for the current session first:
  PS > Set-ExecutionPolicy -ExecutionPolicy Unrestricted -Scope Process

Options:
  -Help, -h, --help    this text

https://github.com/franckferman/PowerShell-Script-GUI-Template
"@
    Write-Host $helpText
}


# Build and display the main GUI.
function Show-MainForm {
    [CmdletBinding()]
    param()

    $MainForm = New-Form -FormTitle "PowerShell Script GUI Template" `
        -FormSize (New-Object System.Drawing.Size(400, 600)) `
        -MaximumSize (New-Object System.Drawing.Size(400, 600)) `
        -MinimumSize (New-Object System.Drawing.Size(400, 600)) `
        -StartPosition "CenterScreen" `
        -Topmost $True `
        -IconPath "$script:ImagesPath\icon.ico" `
        -BackgroundImagePath "$script:ImagesPath\bg.jpg"

    # Banner
    $banner = New-Button -ParentForm $MainForm `
        -Location (New-Object System.Drawing.Size(80, 20)) `
        -Size (New-Object System.Drawing.Size(250, 50)) `
        -Text "" `
        -BackgroundImagePath "$script:ImagesPath\banner.png"

    $banner.Add_Click({ [System.Media.SystemSounds]::Beep.Play() })
    $banner.BackColor = [System.Drawing.Color]::FromName("Transparent")

    # Rename computer
    $RenameComputerBtn = New-Button -ParentForm $MainForm `
        -Location (New-Object System.Drawing.Size(100, 100)) `
        -Size (New-Object System.Drawing.Size(200, 50)) `
        -Text "Rename Computer"

    $RenameComputerBtn.BackColor = [System.Drawing.Color]::FromName("Gray")
    $RenameComputerBtn.Add_Click({ [System.Media.SystemSounds]::Beep.Play(); Show-RenameComputerForm })


    function Show-RenameComputerForm {
        Write-Host "Launching Rename Computer dialog." -ForegroundColor Green

        $RenameComputer_Form = New-Form -FormTitle "Rename Computer - PowerShell Script GUI Template" `
            -FormSize (New-Object System.Drawing.Size(335, 200)) `
            -MaximumSize (New-Object System.Drawing.Size(335, 200)) `
            -MinimumSize (New-Object System.Drawing.Size(335, 200)) `
            -StartPosition "CenterScreen" `
            -Topmost $True `
            -IconPath "$script:ImagesPath\icon.ico" `
            -BackgroundImagePath "$script:ImagesPath\rc.jpg"

        $AcceptBtn = New-Button -ParentForm $RenameComputer_Form `
            -Location (New-Object System.Drawing.Size(85, 100)) `
            -Size (New-Object System.Drawing.Size(75, 25)) `
            -Text "Accept"

        $AcceptBtn.BackColor = [System.Drawing.Color]::FromName("Gray")
        $RenameComputer_Form.AcceptButton = $AcceptBtn

        $AcceptBtn.Add_Click({
                $inputText = $MainTextBox.Text
                if ([string]::IsNullOrWhiteSpace($inputText)) {
                    [System.Windows.Forms.MessageBox]::Show("Please enter a valid computer number.", "Input Validation Failed", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
                }
                else {
                    $RenameComputer_Form.DialogResult = [System.Windows.Forms.DialogResult]::OK
                    $RenameComputer_Form.Close()
                }
            })

        $CancelBtn = New-Button -ParentForm $RenameComputer_Form `
            -Location (New-Object System.Drawing.Size(170, 100)) `
            -Size (New-Object System.Drawing.Size(75, 25)) `
            -Text "Cancel"

        $CancelBtn.BackColor = [System.Drawing.Color]::FromName("Gray")
        $RenameComputer_Form.CancelButton = $CancelBtn

        $CancelBtn.Add_Click({
                $RenameComputer_Form.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
                $RenameComputer_Form.Close()
            })

        $MainLabel = New-Object System.Windows.Forms.Label
        $MainLabel.ForeColor = [System.Drawing.Color]::FromName("Gray")
        $MainLabel.BackColor = [System.Drawing.Color]::FromName("Transparent")
        $MainLabel.Location = New-Object System.Drawing.Point(65, 30)
        $MainLabel.Size = New-Object System.Drawing.Size(186, 20)
        $MainLabel.Text = 'Computer number (example: 15242)'
        $RenameComputer_Form.Controls.Add($MainLabel)

        $MainTextBox = New-Object System.Windows.Forms.TextBox
        $MainTextBox.Location = New-Object System.Drawing.Point(110, 60)
        $MainTextBox.Size = New-Object System.Drawing.Size(100, 20)
        $MainTextBox.MaxLength = 15
        $RenameComputer_Form.Controls.Add($MainTextBox)
        $RenameComputer_Form.Topmost = $true
        $RenameComputer_Form.Add_Shown({ $MainTextBox.Select() })

        $ShowDial = $RenameComputer_Form.ShowDialog()
        if ($ShowDial -eq [System.Windows.Forms.DialogResult]::OK) {
            $Computer_Name = $MainTextBox.Text

            if ($Computer_Name -eq $env:COMPUTERNAME) {
                [System.Windows.Forms.MessageBox]::Show($MainForm, "The computer is already named $Computer_Name.", "Rename Computer", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
                return
            }

            if ($Computer_Name -match '[\\/:*?"<>|]') {
                [System.Windows.Forms.MessageBox]::Show($MainForm, "The name contains invalid characters (\ / : * ? `" < > |).", "Rename Computer", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
                return
            }

            if ($Computer_Name -match '^\d+$') {
                [System.Windows.Forms.MessageBox]::Show($MainForm, "The name cannot be entirely digits.", "Rename Computer", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
                return
            }

            Write-Host "Info: Renaming computer to $Computer_Name." -ForegroundColor Green
            try {
                Rename-Computer -NewName $Computer_Name -Force -ErrorAction Stop
                $restart = [System.Windows.Forms.MessageBox]::Show($MainForm, "Computer renamed to $Computer_Name. Restart now?", "Rename Computer", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
                if ($restart -eq [System.Windows.Forms.DialogResult]::Yes) {
                    Restart-Computer -Force
                }
            }
            catch {
                [System.Windows.Forms.MessageBox]::Show($MainForm, "Failed to rename: $($_.Exception.Message)", "Rename Computer", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        }
    }


    # System info: a simple function wired to a button.
    function Show-SystemInfo {
        $name = $env:COMPUTERNAME
        $os = (Get-CimInstance Win32_OperatingSystem).Caption
        $ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)

        [System.Windows.Forms.MessageBox]::Show(
            $MainForm,
            "Computer: $name`nOS: $os`nRAM: ${ram} GB",
            "System Info",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
    }

    $SystemInfoBtn = New-Button -ParentForm $MainForm `
        -Location (New-Object System.Drawing.Size(100, 180)) `
        -Size (New-Object System.Drawing.Size(200, 50)) `
        -Text "System Info"

    $SystemInfoBtn.BackColor = [System.Drawing.Color]::FromName("Gray")
    $SystemInfoBtn.Add_Click({ [System.Media.SystemSounds]::Beep.Play(); Show-SystemInfo })


    $Example_2_Button = New-Button -ParentForm $MainForm `
        -Location (New-Object System.Drawing.Size(100, 260)) `
        -Size (New-Object System.Drawing.Size(200, 50)) `
        -Text "Example 2"

    $Example_2_Button.BackColor = [System.Drawing.Color]::FromName("Gray")
    $Example_2_Button.Add_Click({ [System.Media.SystemSounds]::Beep.Play(); Write-Host "Info: This is another example." -ForegroundColor Green })


    $Example_3_Button = New-Button -ParentForm $MainForm `
        -Location (New-Object System.Drawing.Size(100, 340)) `
        -Size (New-Object System.Drawing.Size(200, 50)) `
        -Text "Example 3"

    $Example_3_Button.BackColor = [System.Drawing.Color]::FromName("Gray")
    $Example_3_Button.Add_Click({ [System.Media.SystemSounds]::Beep.Play(); Write-Host "Info: This is yet another example." -ForegroundColor Green })


    # Website redirect
    $Website_Redirect_Button = New-Button -ParentForm $MainForm `
        -Location (New-Object System.Drawing.Size(100, 420)) `
        -Size (New-Object System.Drawing.Size(200, 50)) `
        -Text "Redirect to a website"

    $Website_Redirect_Button.BackColor = [System.Drawing.Color]::FromName("Gray")
    $Website_Redirect_Button.Add_Click({ [System.Media.SystemSounds]::Beep.Play(); Write-Host "Action: Redirection to my website." -ForegroundColor Green; Start-Process -WindowStyle Maximized "https://github.com/franckferman/" })


    # About
    $AboutBtn = New-Button -ParentForm $MainForm `
        -Location (New-Object System.Drawing.Size(100, 500)) `
        -Size (New-Object System.Drawing.Size(50, 50)) `
        -Text ""

    $AboutBtn.Add_Click({
            Start-Process -File "$script:WorkingPath\assets\audio\fs0ci3ty.mp3" -WindowStyle Minimized
            Write-Host "Info: Script created by Franck FERMAN (contact@franckferman.fr)." -ForegroundColor Green
            [System.Windows.Forms.MessageBox]::Show($MainForm, "Script created by Franck FERMAN (contact@franckferman.fr)", "PowerShell Script GUI Template", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        })

    $AboutBtn.BackColor = [System.Drawing.Color]::FromName("Transparent")
    $aboutImage = [System.Drawing.Image]::FromFile("$script:ImagesPath\about.png")
    $AboutBtn.BackgroundImage = $aboutImage
    $AboutBtn.BackgroundImageLayout = "Stretch"


    # Quit
    $QuitBtn = New-Button -ParentForm $MainForm `
        -Location (New-Object System.Drawing.Size(250, 500)) `
        -Size (New-Object System.Drawing.Size(50, 50)) `
        -Text ""

    $QuitBtn.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $QuitBtn.BackColor = [System.Drawing.Color]::FromName("Transparent")
    $QuitImg = [System.Drawing.Image]::FromFile("$script:ImagesPath\quit.png")
    $QuitBtn.BackgroundImage = $QuitImg
    $QuitBtn.BackgroundImageLayout = "Stretch"

    $MainForm.ShowDialog() | Out-Null
}


# Entry point: check elevation, load assemblies, launch the GUI.
function Invoke-Main {
    [CmdletBinding()]
    param()

    if (-not (Test-AdminRights)) {
        Write-Host "Administrator rights are required to run this script." -ForegroundColor Red
        Write-Host "Open Windows PowerShell with Run as administrator, then run it again."
        Write-Host "The options: .\PowerShellScriptGUITemplate.ps1 -Help"
        Wait-ForUser
        return
    }

    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    Set-LocationPaths

    Show-MainForm
}


# Handle --help, /?, help and unknown arguments.
$extra = @($Unknown | Where-Object { $_ })
$helpWords = @('--help', '-help', '/?', '/h', '-?', 'help', '--h')

if ($Help -or @($extra | Where-Object { $helpWords -contains $_ }).Count) {
    Show-Help
    return
}

if ($extra.Count) {
    Write-Host "Unknown argument: $($extra -join ' ')" -ForegroundColor Red
    Write-Host 'The options: .\PowerShellScriptGUITemplate.ps1 -Help'
    return
}

Invoke-Main
