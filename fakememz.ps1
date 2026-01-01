Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ========= SCREENSHOT =========
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bmp = New-Object Drawing.Bitmap $screen.Width, $screen.Height
$g = [Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen(0,0,0,0,$screen.Size)
$g.Dispose()

# ========= MAIN FORM =========
$form = New-Object Windows.Forms.Form
$form.FormBorderStyle = 'None'
$form.WindowState = 'Maximized'
$form.TopMost = $true
$form.KeyPreview = $true
$form.BackColor = 'Black'

$form.Add_KeyDown({
    if ($_.KeyCode -eq 'Escape') {
        $form.Close()
    }
})

# ========= DOUBLE BACKGROUND =========
$form.Add_Paint({
    param($s,$e)
    $w = $s.Width
    $h = $s.Height
    $half = [int]($w / 2)

    # left
    $e.Graphics.DrawImage($bmp, 0, 0, $half, $h)
    # right
    $e.Graphics.DrawImage($bmp, $half, 0, $half, $h)
})

# ========= MINI SCREEN POPUPS =========
$rand = New-Object Random
$spawnTimer = New-Object Windows.Forms.Timer
$spawnTimer.Interval = 300

$spawnTimer.Add_Tick({
    $f = New-Object Windows.Forms.Form
    $f.FormBorderStyle = 'None'
    $f.TopMost = $true
    $f.Size = '240,180'
    $f.StartPosition = 'Manual'
    $f.Location = New-Object Drawing.Point(
        $rand.Next(0,$screen.Width-240),
        $rand.Next(0,$screen.Height-180)
    )

    $pb = New-Object Windows.Forms.PictureBox
    $pb.Dock = 'Fill'
    $pb.SizeMode = 'StretchImage'
    $pb.Image = $bmp.Clone()
    $f.Controls.Add($pb)

    $f.Show()

    # auto close after 1 sec
    Start-Sleep -Milliseconds 1000
    $f.Close()
})

# ========= MESSAGE SPAM =========
$msgTimer = New-Object Windows.Forms.Timer
$msgTimer.Interval = 600
$msgTimer.Add_Tick({
    [System.Windows.Forms.MessageBox]::Show(
        "SYSTEM ERROR!",
        "Warning",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    ) | Out-Null
})

# ========= START =========
$spawnTimer.Start()
$msgTimer.Start()
[void]$form.ShowDialog()