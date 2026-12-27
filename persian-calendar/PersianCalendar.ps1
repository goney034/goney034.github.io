param([switch]$SelfTest, [string]$Shot)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Drawing

$pc = New-Object System.Globalization.PersianCalendar
$uq = New-Object System.Globalization.UmAlQuraCalendar
$gMonths = 'ژانویه','فوریه','مارس','آوریل','مه','ژوئن','ژوئیه','اوت','سپتامبر','اکتبر','نوامبر','دسامبر'
$jMonths = 'فروردین','اردیبهشت','خرداد','تیر','مرداد','شهریور','مهر','آبان','آذر','دی','بهمن','اسفند'
$hMonths = 'محرم','صفر','ربیع‌الاول','ربیع‌الثانی','جمادی‌الاول','جمادی‌الثانی','رجب','شعبان','رمضان','شوال','ذی‌القعده','ذی‌الحجه'
$wDays = 'یکشنبه','دوشنبه','سه‌شنبه','چهارشنبه','پنج‌شنبه','جمعه','شنبه'

function Fa($x) { -join ("$x".ToCharArray() | ForEach-Object { if ($_ -ge '0' -and $_ -le '9') { [char](0x06F0 + [int]$_ - 48) } else { $_ } }) }

# Iran lunar month starts for 1405: day of Persian year (1-based) = lunar month. Taken from the official holiday dates.
$starts1405 = @(@(0,10),@(30,11),@(59,12),@(88,1),@(118,2),@(147,3),@(177,4),@(207,5),@(236,6),@(266,7),@(296,8),@(325,9),@(355,10))

function Get-Lunar([datetime]$d) {
    if ($pc.GetYear($d) -eq 1405) {
        $doy = $pc.GetDayOfYear($d)
        for ($i = $starts1405.Count - 1; $i -ge 0; $i--) {
            if ($doy -ge $starts1405[$i][0]) {
                $day = $doy - $starts1405[$i][0] + 1
                if ($starts1405[$i][0] -eq 0) { $day = $doy + 1 }
                return @{ M = $starts1405[$i][1]; D = $day; Approx = $false }
            }
        }
    }
    # shortcut: other years use Umm al-Qura minus one day (can be off by a day); add a table per year when Iran publishes it
    $x = $d.AddDays(-1)
    @{ M = $uq.GetMonth($x); D = $uq.GetDayOfMonth($x); Approx = $true }
}

# "*" at the start = official holiday
$solar = @{
 '1/1'='*عید نوروز';'1/2'='*عید نوروز';'1/3'='*عید نوروز';'1/4'='*عید نوروز';'1/12'='*روز جمهوری اسلامی';'1/13'='*روز طبیعت';'1/25'='روز بزرگداشت عطار';
 '2/1'='روز بزرگداشت سعدی';'2/3'='روز معمار';'2/10'='روز ملی خلیج فارس';'2/11'='روز کارگر';'2/12'='روز معلم';'2/25'='روز بزرگداشت فردوسی';'2/28'='روز بزرگداشت خیام';
 '3/3'='سالروز آزادسازی خرمشهر';'3/14'='*رحلت امام خمینی';'3/15'='*قیام ۱۵ خرداد';
 '4/1'='روز اصناف';'4/10'='روز صنعت و معدن';'4/14'='روز قلم';
 '5/8'='روز بزرگداشت سهروردی';'5/17'='روز خبرنگار';
 '6/1'='روز پزشک';'6/4'='روز کارمند';'6/5'='روز داروساز';'6/27'='روز شعر و ادب فارسی';'6/31'='آغاز هفتهٔ دفاع مقدس';
 '7/7'='روز آتش‌نشانی';'7/8'='روز بزرگداشت مولوی';'7/13'='روز نیروی انتظامی';'7/20'='روز بزرگداشت حافظ';
 '8/7'='روز کوروش بزرگ';'8/13'='روز دانش‌آموز';'8/24'='روز کتاب و کتابخوانی';
 '9/5'='روز بسیج';'9/7'='روز نیروی دریایی';'9/16'='روز دانشجو';'9/30'='شب یلدا';
 '10/5'='روز ایمنی در برابر زلزله';'11/12'='بازگشت امام خمینی';'11/19'='روز نیروی هوایی';'11/22'='*پیروزی انقلاب اسلامی';
 '12/5'='روز مهندس';'12/15'='روز درختکاری';'12/29'='*ملی شدن صنعت نفت'
}
$lunar = @{
 '1/1'='آغاز سال هجری قمری';'1/9'='*تاسوعای حسینی';'1/10'='*عاشورای حسینی';'1/12'='شهادت امام سجاد (ع)';
 '2/20'='*اربعین حسینی';'2/28'='*رحلت پیامبر و شهادت امام حسن (ع)';
 '3/8'='*شهادت امام حسن عسکری (ع)';'3/17'='*ولادت پیامبر و امام صادق (ع)';
 '5/5'='ولادت حضرت زینب (س) و روز پرستار';'6/3'='*شهادت حضرت فاطمه (س)';'6/20'='ولادت حضرت فاطمه (س) و روز مادر';
 '7/13'='*ولادت امام علی (ع) و روز پدر';'7/27'='*مبعث پیامبر';
 '8/11'='ولادت حضرت علی‌اکبر (ع) و روز جوان';'8/15'='*نیمهٔ شعبان';
 '9/15'='ولادت امام حسن (ع)';'9/19'='شب قدر';'9/21'='*شهادت امام علی (ع)';'9/23'='شب قدر';
 '10/1'='*عید فطر';'10/2'='*تعطیل عید فطر';'10/25'='*شهادت امام صادق (ع)';
 '11/1'='ولادت حضرت معصومه (س) و روز دختر';'11/11'='ولادت امام رضا (ع)';
 '12/7'='شهادت امام باقر (ع)';'12/9'='روز عرفه';'12/10'='*عید قربان';'12/18'='*عید غدیر خم'
}
$world = @{ '1/1'='آغاز سال میلادی';'3/8'='روز جهانی زن';'4/22'='روز زمین';'5/1'='روز جهانی کارگر';'6/5'='روز جهانی محیط زیست';'10/5'='روز جهانی معلم';'12/25'='کریسمس' }

function Get-Events([datetime]$d) {
    $h = Get-Lunar $d
    $list = @($solar["$($pc.GetMonth($d))/$($pc.GetDayOfMonth($d))"], $lunar["$($h.M)/$($h.D)"], $world["$($d.Month)/$($d.Day)"])
    if ($h.M -eq 2 -and (Get-Lunar $d.AddDays(1)).M -eq 3) { $list += '*شهادت امام رضا (ع)' }
    $list | Where-Object { $_ }
}
function Test-Holiday([datetime]$d) { $d.DayOfWeek -eq 'Friday' -or [bool](Get-Events $d | Where-Object { $_.StartsWith('*') }) }

if ($SelfTest) {
    $fail = 0
    $cases = @{ '1/24'='صادق';'3/6'='قربان';'3/14'='غدیر';'4/4'='عاشورا';'5/13'='اربعین';'5/22'='رضا';'6/8'='پیامبر';'8/22'='فاطمه';'10/2'='علی';'10/16'='مبعث';'11/4'='شعبان';'12/9'='علی';'12/19'='فطر' }
    foreach ($k in $cases.Keys) {
        $m, $day = $k.Split('/')
        $ev = (Get-Events $pc.ToDateTime(1405, $m, $day, 12, 0, 0, 0)) -join ' '
        if ($ev -notmatch $cases[$k]) { Write-Host "FAIL 1405/$k : $ev"; $fail++ }
    }
    Write-Host "self-test: $($cases.Count - $fail)/$($cases.Count) passed"
    exit $fail
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
  Title="تقویم شمسی" Width="360" Height="680" WindowStyle="None" AllowsTransparency="True" Background="Transparent"
  Topmost="True" ShowInTaskbar="False" FontFamily="Vazirmatn, Segoe UI" Foreground="White">
 <Window.Resources>
  <Style TargetType="Button">
   <Setter Property="Foreground" Value="White"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Background" Value="Transparent"/><Setter Property="BorderBrush" Value="Transparent"/>
   <Setter Property="Template"><Setter.Value>
    <ControlTemplate TargetType="Button">
     <Grid>
      <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1.5" CornerRadius="14"/>
      <Border x:Name="hover" Background="#30FFFFFF" CornerRadius="14" Opacity="0"/>
      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
     </Grid>
     <ControlTemplate.Triggers>
      <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="hover" Property="Opacity" Value="1"/></Trigger>
      <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="hover" Property="Opacity" Value="1"/></Trigger>
     </ControlTemplate.Triggers>
    </ControlTemplate>
   </Setter.Value></Setter>
  </Style>
 </Window.Resources>
 <Grid>
  <Grid x:Name="Panel" Margin="8" Visibility="Collapsed" RenderTransformOrigin="1,0.5">
   <Grid.RenderTransform><ScaleTransform x:Name="Scale"/></Grid.RenderTransform>
   <Border x:Name="Blur" CornerRadius="32"/>
   <Border CornerRadius="32" BorderThickness="1.2">
    <Border.Background>
     <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
      <GradientStop Color="#D93A5378" Offset="0"/><GradientStop Color="#D9162642" Offset="0.45"/><GradientStop Color="#E00E1A30" Offset="1"/>
     </LinearGradientBrush>
    </Border.Background>
    <Border.BorderBrush>
     <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
      <GradientStop Color="#B0FFFFFF" Offset="0"/><GradientStop Color="#20FFFFFF" Offset="0.5"/><GradientStop Color="#60FFFFFF" Offset="1"/>
     </LinearGradientBrush>
    </Border.BorderBrush>
   </Border>
   <DockPanel Margin="16" FlowDirection="RightToLeft">
    <Grid x:Name="Header" DockPanel.Dock="Top" Background="Transparent" Cursor="SizeAll">
     <Grid.ColumnDefinitions><ColumnDefinition Width="38"/><ColumnDefinition/><ColumnDefinition Width="38"/></Grid.ColumnDefinitions>
     <Button x:Name="Prev" Content="‹" FontSize="24" Height="38" ToolTip="ماه قبل" AutomationProperties.Name="ماه قبل"/>
     <Button x:Name="Title" Grid.Column="1" FontSize="20" FontWeight="Bold" Margin="24,0" ToolTip="انتخاب ماه و سال"/>
     <Button x:Name="Next" Grid.Column="2" Content="›" FontSize="24" Height="38" ToolTip="ماه بعد" AutomationProperties.Name="ماه بعد"/>
    </Grid>
    <TextBlock x:Name="Sub" DockPanel.Dock="Top" HorizontalAlignment="Center" FontSize="12" Foreground="#C0FFFFFF" Margin="0,2,0,10"/>
    <UniformGrid x:Name="Week" DockPanel.Dock="Top" Columns="7"/>
    <Grid DockPanel.Dock="Top" Height="276">
     <UniformGrid x:Name="Days" Columns="7" Rows="6"/>
     <Border x:Name="Picker" Visibility="Collapsed" Background="#FA162642" CornerRadius="20" Padding="10">
      <DockPanel>
       <Grid DockPanel.Dock="Top">
        <Grid.ColumnDefinitions><ColumnDefinition Width="44"/><ColumnDefinition/><ColumnDefinition Width="44"/></Grid.ColumnDefinitions>
        <Button x:Name="YearPrev" Content="‹" FontSize="22" Height="40" AutomationProperties.Name="سال قبل"/>
        <TextBox x:Name="YearBox" Grid.Column="1" MaxLength="4" Width="90" FontSize="18" TextAlignment="Center" VerticalAlignment="Center" Background="#20FFFFFF" Foreground="White" CaretBrush="White" BorderBrush="#50FFFFFF" AutomationProperties.Name="سال"/>
        <Button x:Name="YearNext" Grid.Column="2" Content="›" FontSize="22" Height="40" AutomationProperties.Name="سال بعد"/>
       </Grid>
       <Button x:Name="TodayBtn" DockPanel.Dock="Bottom" Content="برو به امروز" Height="34" Foreground="#F2B632"/>
       <UniformGrid x:Name="Months" Columns="3" Rows="4"/>
      </DockPanel>
     </Border>
    </Grid>
    <StackPanel DockPanel.Dock="Bottom" Margin="0,8,0,0">
     <StackPanel Orientation="Horizontal" Margin="0,0,0,4">
      <Button x:Name="TabNote" Content="یادداشت" FontSize="12" Padding="14,4" Height="28" Width="90"/>
      <Button x:Name="TabList" Content="چک‌لیست" FontSize="12" Height="28" Width="90" Margin="6,0,0,0"/>
     </StackPanel>
     <Grid Height="112">
      <TextBox x:Name="Note" AcceptsReturn="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" MaxLength="2000"
        Background="#20FFFFFF" Foreground="White" CaretBrush="White" BorderBrush="#50FFFFFF" Padding="8,6" FontSize="13" AutomationProperties.Name="یادداشت این روز"/>
      <DockPanel x:Name="ListPane" Visibility="Collapsed">
       <Grid DockPanel.Dock="Top" Margin="0,0,0,4">
        <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="34"/></Grid.ColumnDefinitions>
        <TextBox x:Name="NewItem" MaxLength="200" Padding="6,3" Background="#20FFFFFF" Foreground="White" CaretBrush="White" BorderBrush="#50FFFFFF" ToolTip="کار جدید را بنویس و Enter بزن" AutomationProperties.Name="کار جدید"/>
        <Button x:Name="AddItem" Grid.Column="1" Content="+" FontSize="18" AutomationProperties.Name="افزودن کار"/>
       </Grid>
       <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="Items"/></ScrollViewer>
      </DockPanel>
     </Grid>
    </StackPanel>
    <Border Background="#20FFFFFF" CornerRadius="20" Padding="14,10" Margin="0,10,0,0">
     <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="Info"/></ScrollViewer>
    </Border>
   </DockPanel>
  </Grid>
  <Button x:Name="Bubble" Width="64" Height="64" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="6" AutomationProperties.Name="باز کردن تقویم">
   <Button.Template>
    <ControlTemplate TargetType="Button">
     <Grid>
      <Ellipse StrokeThickness="1.5" Stroke="#90FFFFFF">
       <Ellipse.Fill><RadialGradientBrush GradientOrigin="0.3,0.25"><GradientStop Color="#F08FB4E8" Offset="0"/><GradientStop Color="#E62B4A7A" Offset="0.55"/><GradientStop Color="#F0101E38" Offset="1"/></RadialGradientBrush></Ellipse.Fill>
      </Ellipse>
      <Ellipse Width="26" Height="12" Margin="0,7,0,0" VerticalAlignment="Top" Fill="#50FFFFFF"/>
      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
     </Grid>
    </ControlTemplate>
   </Button.Template>
   <StackPanel>
    <TextBlock x:Name="BubbleDay" FontSize="22" FontWeight="Bold" Foreground="White" HorizontalAlignment="Center" Margin="0,0,0,-5"/>
    <TextBlock x:Name="BubbleMonth" FontSize="10" Foreground="White" HorizontalAlignment="Center"/>
   </StackPanel>
  </Button>
 </Grid>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
'Panel','Scale','Blur','Header','Prev','Next','Title','Sub','Week','Days','Info','Bubble','BubbleDay','BubbleMonth','Note','Picker','YearBox','YearPrev','YearNext','TodayBtn','Months','TabNote','TabList','ListPane','NewItem','AddItem','Items' |
    ForEach-Object { Set-Variable $_ $win.FindName($_) -Scope Script }

function New-Text($text, $size, $color) {
    $t = New-Object Windows.Controls.TextBlock
    $t.Text = $text; $t.FontSize = $size; $t.Foreground = $color; $t.TextWrapping = 'Wrap'; $t.HorizontalAlignment = 'Center'
    $t
}

# notes: one text per day, keyed by Gregorian date
$notesFile = Join-Path $env:APPDATA 'PersianBubbleCalendar.notes.json'
$notes = @{}
if (Test-Path $notesFile) {
    try { (Get-Content $notesFile -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $notes[$_.Name] = $_.Value } }
    catch { Copy-Item $notesFile "$notesFile.bad" -Force }  # never overwrite notes we could not read
}
function Get-Key([datetime]$d) { $d.ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) }
$checksFile = Join-Path $env:APPDATA 'PersianBubbleCalendar.checklists.json'
$checks = @{}
if (Test-Path $checksFile) {
    try { (Get-Content $checksFile -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $checks[$_.Name] = @($_.Value) } }
    catch { Copy-Item $checksFile "$checksFile.bad" -Force }
}
function Save-Checks {
    ConvertTo-Json $checks -Depth 4 | Set-Content "$checksFile.tmp" -Encoding UTF8
    Move-Item "$checksFile.tmp" $checksFile -Force
    Update-Marks
}
function Update-Marks { foreach ($c in $Days.Children) { if ($c.Tag) { Set-DayLabel $c } } }
function Show-Checks {
    $Items.Children.Clear()
    foreach ($item in @($checks[(Get-Key $script:noteDay)])) {
        if (-not $item) { continue }
        $row = New-Object Windows.Controls.DockPanel
        $del = New-Object Windows.Controls.Button
        $del.Content = '×'; $del.Width = 26; $del.Height = 22; $del.Tag = $item; $del.ToolTip = 'حذف'
        [Windows.Automation.AutomationProperties]::SetName($del, "حذف $($item.t)")
        [Windows.Controls.DockPanel]::SetDock($del, 'Right')  # mirrored by RTL: shows on the left
        $del.Add_Click({ param($s, $e)
            $key = Get-Key $script:noteDay
            $rest = @($checks[$key] | Where-Object { -not [object]::ReferenceEquals($_, $s.Tag) })
            if ($rest.Count) { $checks[$key] = $rest } else { $checks.Remove($key) }
            Save-Checks; Show-Checks
        })
        $box = New-Object Windows.Controls.CheckBox
        $box.Content = $item.t; $box.IsChecked = [bool]$item.done; $box.Tag = $item; $box.Foreground = 'White'
        $box.Opacity = if ($item.done) { 0.55 } else { 1 }
        $box.VerticalContentAlignment = 'Center'
        $box.Add_Click({ param($s, $e) $s.Tag.done = [bool]$s.IsChecked; $s.Opacity = if ($s.IsChecked) { 0.55 } else { 1 }; Save-Checks })
        [void]$row.Children.Add($del); [void]$row.Children.Add($box)
        [void]$Items.Children.Add($row)
    }
}
function Add-Check {
    $text = $NewItem.Text.Trim()
    if (-not $text) { return }
    $key = Get-Key $script:noteDay
    $checks[$key] = @(@($checks[$key]) + [pscustomobject]@{ t = $text; done = $false } | Where-Object { $_ })
    $NewItem.Text = ''
    Save-Checks; Show-Checks
}
function Set-Tab($list) {
    $ListPane.Visibility = if ($list) { 'Visible' } else { 'Collapsed' }
    $Note.Visibility = if ($list) { 'Collapsed' } else { 'Visible' }
    $TabList.Background = if ($list) { '#40FFFFFF' } else { 'Transparent' }
    $TabNote.Background = if ($list) { 'Transparent' } else { '#40FFFFFF' }
}
function Set-DayLabel($b) {
    $key = Get-Key $b.Tag
    $mark = if ($notes.ContainsKey($key) -or $checks.ContainsKey($key)) { "`n•" } else { '' }
    $b.Content = (Fa $pc.GetDayOfMonth($b.Tag)) + $mark
}
function Save-Note {
    if (-not $script:noteDay) { return }
    $key = Get-Key $script:noteDay
    if ($Note.Text.Trim()) { $notes[$key] = $Note.Text } else { $notes.Remove($key) }
    ConvertTo-Json $notes | Set-Content "$notesFile.tmp" -Encoding UTF8
    Move-Item "$notesFile.tmp" $notesFile -Force
    Update-Marks
}

function Show-Info([datetime]$d) {
    $script:noteDay = $null  # loading a day must not save it
    $Note.Text = "$($notes[(Get-Key $d)])"
    $script:noteDay = $d
    Show-Checks
    $h = Get-Lunar $d
    $Info.Children.Clear()
    $approx = if ($h.Approx) { ' (تقریبی)' } else { '' }
    [void]$Info.Children.Add((New-Text (Fa "$($wDays[[int]$d.DayOfWeek]) $($pc.GetDayOfMonth($d)) $($jMonths[$pc.GetMonth($d)-1])") 15 'White'))
    [void]$Info.Children.Add((New-Text (Fa "$($d.Day) $($gMonths[$d.Month-1]) $($d.Year)  •  $($h.D) $($hMonths[$h.M-1])$approx") 11 '#B0FFFFFF'))
    $events = @(Get-Events $d)
    if (-not $events) { [void]$Info.Children.Add((New-Text 'مناسبتی ثبت نشده' 12 '#90FFFFFF')) }
    foreach ($e in $events) {
        $color = if ($e.StartsWith('*')) { '#FF8A8A' } else { '#FFD27A' }
        [void]$Info.Children.Add((New-Text $e.TrimStart('*') 13 $color))
    }
}

function Show-Month {
    $first = $pc.ToDateTime($script:year, $script:month, 1, 12, 0, 0, 0)
    $count = $pc.GetDaysInMonth($script:year, $script:month)
    $last = $first.AddDays($count - 1)
    $Title.Content = Fa "$($jMonths[$script:month-1]) $($script:year)"
    $Sub.Text = Fa "$($gMonths[$first.Month-1]) – $($gMonths[$last.Month-1]) $($last.Year)"
    $Days.Children.Clear()
    for ($i = 0; $i -lt (([int]$first.DayOfWeek + 1) % 7); $i++) { [void]$Days.Children.Add((New-Object Windows.Controls.Border)) }
    for ($n = 0; $n -lt $count; $n++) {
        $d = $first.AddDays($n)
        $b = New-Object Windows.Controls.Button
        $b.Margin = 2; $b.FontSize = 15; $b.Tag = $d; 
        Set-DayLabel $b
        if (Test-Holiday $d) { $b.Foreground = '#FF8A8A' }
        if (Get-Events $d) { $b.Background = '#18FFFFFF' }
        if ($d.Date -eq (Get-Date).Date) { $b.BorderBrush = '#F2B632'; $b.Background = '#50F2B632'; $b.FontWeight = 'Bold' }
        $b.Add_Click({ param($s, $e) Show-Info $s.Tag })
        [void]$Days.Children.Add($b)
    }
}

function Show-Today {
    $now = Get-Date
    $script:today = $now.Date
    $script:year = $pc.GetYear($now); $script:month = $pc.GetMonth($now)
    $BubbleDay.Text = Fa $pc.GetDayOfMonth($now)
    $BubbleMonth.Text = $jMonths[$script:month - 1]
    Show-Month; Show-Info $now
}

# Umm al-Qura only covers about 1279-1456, so keep the year inside a safe range
function Set-Year($y) { $script:year = [Math]::Max(1300, [Math]::Min(1450, [int]$y)); $YearBox.Text = "$($script:year)" }
function Read-Year {
    $digits = -join ($YearBox.Text.ToCharArray() | ForEach-Object { $n = [char]::GetNumericValue($_); if ($n -ge 0) { [int]$n } })
    Set-Year $(if ($digits.Length -eq 4) { $digits } else { $script:year })
}
function Show-Picker($on) {
    if (-not $on) { $Picker.Visibility = 'Collapsed'; return }
    Set-Year $script:year
    foreach ($b in $Months.Children) { $b.Background = if ($b.Tag -eq $script:month) { '#50F2B632' } else { 'Transparent' } }
    $Picker.Visibility = 'Visible'
}
function Select-Month($m) {
    Read-Year
    $script:month = $m
    Show-Picker $false
    Show-Month
    Show-Info $pc.ToDateTime($script:year, $m, 1, 12, 0, 0, 0)
}

function Move-Month($step) {
    $m = $script:month + $step
    if ($m -lt 1) { $m = 12; $script:year-- } elseif ($m -gt 12) { $m = 1; $script:year++ }
    if ($script:year -lt 1300 -or $script:year -gt 1450) { $script:year -= $step; return }
    $script:month = $m
    Show-Month
}

# position: docked to the left or right screen edge
$cfgFile = Join-Path $env:APPDATA 'PersianBubbleCalendar.json'
function Set-Top {
    $wa = [Windows.SystemParameters]::WorkArea
    $top = $script:cy - $win.Height / 2  # bubble sits in the middle; the empty window may leave the screen
    if ($script:open) { $top = [Math]::Max($wa.Top, [Math]::Min($top, $wa.Bottom - $win.Height)) }
    $win.Top = $top
}
function Set-Dock($side, $cy) {
    $wa = [Windows.SystemParameters]::WorkArea
    $script:side = $side
    $script:cy = [Math]::Max($wa.Top + 38, [Math]::Min($cy, $wa.Bottom - 38))
    $win.Left = if ($side -eq 'left') { $wa.Left } else { $wa.Right - $win.Width }
    Set-Top
    $Bubble.HorizontalAlignment = if ($side -eq 'left') { 'Left' } else { 'Right' }
    $Panel.RenderTransformOrigin = New-Object Windows.Point $(if ($side -eq 'left') { 0 } else { 1 }), 0.5
}
function Save-Dock($centerX, $cy) {
    $wa = [Windows.SystemParameters]::WorkArea
    $side = if ($centerX -lt $wa.Left + $wa.Width / 2) { 'left' } else { 'right' }
    Set-Dock $side $cy
    @{ side = $script:side; cy = $script:cy } | ConvertTo-Json | Set-Content $cfgFile
}
function Get-Cursor($e) {
    $m = [Windows.PresentationSource]::FromVisual($win).CompositionTarget.TransformFromDevice
    $m.Transform($win.PointToScreen($e.GetPosition($win)))
}

# frosted glass: blurred snapshot of what is behind the panel, taken just before it opens
function Set-Glass {
    try {
        $m = [Windows.PresentationSource]::FromVisual($win).CompositionTarget.TransformToDevice
        $w = [int](($win.Width - 16) * $m.M11); $h = [int](($win.Height - 16) * $m.M22)
        $bmp = New-Object System.Drawing.Bitmap $w, $h
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen([int](($win.Left + 8) * $m.M11), [int](($win.Top + 8) * $m.M22), 0, 0, $bmp.Size)
        # downscale then upscale = cheap blur that keeps the rounded corners sharp
        $small = New-Object System.Drawing.Bitmap $bmp, ([int]($w / 14)), ([int]($h / 14))
        $ms = New-Object System.IO.MemoryStream
        $small.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $ms.Position = 0
        $img = [Windows.Media.Imaging.BitmapFrame]::Create($ms, 'None', 'OnLoad')
        $brush = New-Object Windows.Media.ImageBrush $img
        [Windows.Media.RenderOptions]::SetBitmapScalingMode($Blur, 'HighQuality')
        $Blur.Background = $brush
        $g.Dispose(); $bmp.Dispose(); $small.Dispose(); $ms.Dispose()
    } catch { $Blur.Background = $null }  # the glass gradient still works without the snapshot
}

function Start-Pop($from, $to, $ms, $done) {
    $a = New-Object Windows.Media.Animation.DoubleAnimation $from, $to, ([Windows.Duration][TimeSpan]::FromMilliseconds($ms))
    $ease = New-Object Windows.Media.Animation.BackEase
    $ease.Amplitude = 0.45; $ease.EasingMode = if ($to -gt $from) { 'EaseOut' } else { 'EaseIn' }
    $a.EasingFunction = $ease
    if ($done) { $a.Add_Completed($done) }
    $Scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $a.Clone())
    $Scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $a)
}

$script:open = $false
function Open-Panel {
    $closeTimer.Stop()
    if ($script:open) { return }
    $script:open = $true
    $hoverTimer.Stop()
    Set-Top
    Set-Glass
    Show-Today
    $Bubble.Visibility = 'Hidden'; $Panel.Visibility = 'Visible'
    Start-Pop 0.12 1 420 $null
    $closeTimer.Start()  # closes again if the pointer never reaches the panel
}
function Close-Panel {
    if (-not $script:open) { return }
    $script:open = $false
    Show-Picker $false
    Start-Pop 1 0.12 260 { if (-not $script:open) { $Panel.Visibility = 'Collapsed'; Set-Top; $Bubble.Visibility = 'Visible' } }
}

$closeTimer = New-Object Windows.Threading.DispatcherTimer
$closeTimer.Interval = [TimeSpan]::FromMilliseconds(500)
$closeTimer.Add_Tick({
    if ($Panel.IsMouseOver -or $win.ContextMenu.IsOpen -or ($win.IsActive -and ($Note.IsKeyboardFocused -or $NewItem.IsKeyboardFocused -or $YearBox.IsKeyboardFocused))) { return }
    $closeTimer.Stop(); Close-Panel
})

# hover opens after a short pause, which leaves time to grab and drag the bubble
$hoverTimer = New-Object Windows.Threading.DispatcherTimer
$hoverTimer.Interval = [TimeSpan]::FromMilliseconds(350)
$hoverTimer.Add_Tick({ $hoverTimer.Stop(); if (-not $script:drag) { Open-Panel } })
$Bubble.Add_MouseEnter({ if (-not $script:drag) { $hoverTimer.Start() } })
$Bubble.Add_MouseLeave({ $hoverTimer.Stop() })
$Bubble.Add_PreviewMouseLeftButtonDown({ param($s, $e)
    $hoverTimer.Stop()
    $p = Get-Cursor $e
    $script:drag = @{ X = $p.X; Y = $p.Y; Left = $win.Left; Top = $win.Top; Moved = $false }
    [void]$Bubble.CaptureMouse()
    $e.Handled = $true
})
$Bubble.Add_PreviewMouseMove({ param($s, $e)
    if (-not $script:drag) { return }
    $p = Get-Cursor $e
    $dx = $p.X - $script:drag.X; $dy = $p.Y - $script:drag.Y
    if ([Math]::Abs($dx) + [Math]::Abs($dy) -gt 6) { $script:drag.Moved = $true }
    if ($script:drag.Moved) { $win.Left = $script:drag.Left + $dx; $win.Top = $script:drag.Top + $dy }
})
$Bubble.Add_PreviewMouseLeftButtonUp({ param($s, $e)
    if (-not $script:drag) { return }
    $moved = $script:drag.Moved
    $script:drag = $null
    $Bubble.ReleaseMouseCapture()
    $e.Handled = $true
    if (-not $moved) { Open-Panel; return }
    $edge = if ($script:side -eq 'left') { 38 } else { $win.Width - 38 }
    Save-Dock ($win.Left + $edge) ($win.Top + $win.Height / 2)
})
$Bubble.Add_Click({ Open-Panel })
$Panel.Add_MouseEnter({ $closeTimer.Stop() })
$Panel.Add_MouseLeave({ $closeTimer.Start() })
$Note.Add_TextChanged({ Save-Note })
$Prev.Add_Click({ Move-Month -1 })
$Next.Add_Click({ Move-Month 1 })
$Title.Add_Click({ Show-Picker ($Picker.Visibility -ne 'Visible') })
$TodayBtn.Add_Click({ Show-Picker $false; Show-Today })
$YearPrev.Add_Click({ Read-Year; Set-Year ($script:year - 1) })
$YearNext.Add_Click({ Read-Year; Set-Year ($script:year + 1) })
$YearBox.Add_LostFocus({ Read-Year })
$TabNote.Add_Click({ Set-Tab $false })
$TabList.Add_Click({ Set-Tab $true })
$AddItem.Add_Click({ Add-Check })
$NewItem.Add_KeyDown({ param($s, $e) if ($e.Key -eq 'Return') { Add-Check; $e.Handled = $true } })
$win.Add_KeyDown({ param($s, $e) if ($e.Key -eq 'Escape') { Close-Panel } })

$Header.Add_MouseLeftButtonDown({
    $win.DragMove()
    Save-Dock ($win.Left + $win.Width / 2) ($win.Top + $win.Height / 2)
})

# right-click menu
$startLink = Join-Path ([Environment]::GetFolderPath('Startup')) 'PersianBubbleCalendar.lnk'
$menu = New-Object Windows.Controls.ContextMenu
$menu.FlowDirection = 'RightToLeft'
$auto = New-Object Windows.Controls.MenuItem
$auto.Header = 'اجرا همراه ویندوز'; $auto.IsCheckable = $true; $auto.IsChecked = Test-Path $startLink
$auto.Add_Click({
    if (-not $auto.IsChecked) { Remove-Item $startLink -ErrorAction SilentlyContinue; return }
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($startLink)
    if ($PSCommandPath) {
        $s.TargetPath = 'powershell.exe'
        $s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -STA -File `"$PSCommandPath`""
    } else { $s.TargetPath = [Diagnostics.Process]::GetCurrentProcess().MainModule.FileName }
    $s.WindowStyle = 7
    $s.Save()
})
$quit = New-Object Windows.Controls.MenuItem
$quit.Header = 'بستن تقویم'; $quit.Add_Click({ $win.Close() })
[void]$menu.Items.Add($auto); [void]$menu.Items.Add($quit)
$win.ContextMenu = $menu

$dayTimer = New-Object Windows.Threading.DispatcherTimer
$dayTimer.Interval = [TimeSpan]::FromMinutes(1)
$dayTimer.Add_Tick({ if ((Get-Date).Date -ne $script:today) { Show-Today } })
$dayTimer.Start()

foreach ($n in 'ش','ی','د','س','چ','پ','ج') { [void]$Week.Children.Add((New-Text $n 12 '#90FFFFFF')) }
for ($i = 1; $i -le 12; $i++) {
    $b = New-Object Windows.Controls.Button
    $b.Content = $jMonths[$i - 1]; $b.Tag = $i; $b.Margin = 2
    $b.Add_Click({ param($s, $e) Select-Month $s.Tag })
    [void]$Months.Children.Add($b)
}
Set-Tab $false
Show-Today

$side = 'right'; $cy = [Windows.SystemParameters]::WorkArea.Height / 2
if (Test-Path $cfgFile) { try { $c = Get-Content $cfgFile -Raw | ConvertFrom-Json; $side = $c.side; $cy = if ($c.cy) { $c.cy } else { $c.top + $win.Height / 2 } } catch {} }
Set-Dock $side $cy

function Save-Image($path) {
    $win.UpdateLayout()
    $r = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$win.Width), ([int]$win.Height), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
    $r.Render($win.Content)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($r))
    $f = [IO.File]::Create($path); $enc.Save($f); $f.Close()
}
if ($Shot) {  # CI smoke test: open, write a note, render to PNG, exit non-zero on any error
    $win.Add_ContentRendered({
        try {
            $Error.Clear()
            Open-Panel
            $Note.Text = 'یادداشت آزمایشی'
            $saved = (Get-Content $notesFile -Raw -Encoding UTF8 | ConvertFrom-Json).(Get-Key $script:noteDay)
            if ($saved -ne 'یادداشت آزمایشی') { throw "note not saved: $saved" }
            $Panel.Visibility = 'Visible'; $Scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $null); $Scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $null)
            $Blur.Background = $null
            $win.UpdateLayout()
            Save-Image $Shot
            Set-Tab $true
            $NewItem.Text = 'خرید نان'; Add-Check; $NewItem.Text = 'تماس با علی'; Add-Check
            $Items.Children[0].Children[1].IsChecked = $true
            $Items.Children[0].Children[1].RaiseEvent((New-Object Windows.RoutedEventArgs ([Windows.Controls.Button]::ClickEvent)))
            $Items.Children[1].Children[0].RaiseEvent((New-Object Windows.RoutedEventArgs ([Windows.Controls.Button]::ClickEvent)))
            $list = @((Get-Content $checksFile -Raw -Encoding UTF8 | ConvertFrom-Json).(Get-Key $script:noteDay))
            if ($list.Count -ne 1 -or -not $list[0].done) { throw "checklist not saved: $($list | ConvertTo-Json)" }
            Save-Image ($Shot -replace '\.png$', '-list.png')
            Show-Picker $true; $YearBox.Text = '۱۴۰۸'; Read-Year
            if ($script:year -ne 1408) { throw "year: $($script:year)" }
            Save-Image ($Shot -replace '\.png$', '-picker.png')
            Select-Month 3
            if ($Title.Content -ne (Fa 'خرداد 1408')) { throw "title: $($Title.Content)" }
            Close-Panel; $script:open = $false; Set-Dock 'left' 50
            if ([Math]::Abs($win.Top + $win.Height / 2 - $script:cy) -gt 1 -or $script:cy -gt 60) { throw "bubble top: $($win.Top) $($script:cy)" }
            Move-Month 1; Move-Month -1
            $script:failed = $Error.Count
            $Error | ForEach-Object { Write-Host "$_ $($_.InvocationInfo.PositionMessage)" }
        } catch { Write-Host $_; $script:failed = 1 }
        $win.Close()
    })
}
[void]$win.ShowDialog()
if ($Shot) { exit [int]($script:failed -ne 0) }
