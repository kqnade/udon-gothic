# スクリプトファイルがある場所に移動する
Set-Location -Path $PSScriptRoot

# ini から VERSION を取得
$ini = Get-Content .\build.ini
$version = ($ini | Select-String -Pattern "VERSION").ToString().Split("=")[1].Trim()
# 各ファイルを置くフォルダを作成
New-Item -ItemType Directory -Force -Path ".\release_files\"
# ビルドフォルダを削除
Remove-Item -Path .\build -Recurse -Force

# Regular (400) と Bold (700) だけ。各回が両方のウェイトを書く。
# 35 は 3:5 幅。LG は OpenMono の calt を残す。NF は Nerd Fonts を足す。
$option_and_output_folder = @(
    @("--nerd-font", "NF-"), # 1:2幅 + Nerd Fonts
    @("--35 --nerd-font", "35NF-"), # 3:5幅 + Nerd Fonts
    @("--nerd-font --liga", "NFLG-"), # 1:2幅 + Nerd Fonts + リガチャ
    @("--35 --nerd-font --liga", "35NFLG-"), # 3:5幅 + Nerd Fonts + リガチャ
    @("", "-"), # 1:2幅
    @("--35", "35-"), # 3:5幅
    @("--liga", "LG-"), # 1:2幅 + リガチャ
    @("--35 --liga", "35LG-") # 3:5幅 + リガチャ
)

# 各ワーカーは "ok TOKEN" か "ng TOKEN" だけを返す。
# 外部コマンドの標準出力をそのまま返すと、成功ログまで失敗扱いになる。
$results = @(
    $option_and_output_folder | Foreach-Object -ThrottleLimit 4 -Parallel {
        $opt = $_[0].Trim()
        $token = $_[1]
        $ff = "C:\Program Files (x86)\FontForgeBuilds\bin\ffpython.exe"
        $ffArgs = @("--do-not-delete-build-dir")
        if ($opt.Length -gt 0) {
            $ffArgs += ($opt -split '\s+')
        }
        Write-Host "fontforge script start. option: `"$opt`""
        & $ff .\fontforge_script.py @ffArgs | Out-Host
        if ($LASTEXITCODE -ne 0) {
            Write-Error "fontforge failed for $token"
            return "ng $token"
        }
        Write-Host "fonttools script start. option: `"$token`""
        & python .\fonttools_script.py $token | Out-Host
        if ($LASTEXITCODE -ne 0) {
            Write-Error "fonttools failed for $token"
            return "ng $token"
        }
        return "ok $token"
    }
)
$ok = @($results | Where-Object { $_ -like "ok *" })
$failed = @($results | Where-Object { $_ -like "ng *" })
if ($ok.Count -ne $option_and_output_folder.Count -or $failed.Count -gt 0) {
    Write-Error ("Build failed. ok=$($ok.Count)/$($option_and_output_folder.Count) failed=$($failed -join ', ')")
    exit 1
}

$move_file_src_dest = @(
    @("UdonGothic*-*.ttf", "UdonGothic_$version")
)

$timestamp = Get-Date -Format "yyyyMMddHHmmss"
$move_dir = ".\release_files\build_$timestamp"

$move_file_src_dest | Foreach-Object {
    $folder_path = "$move_dir\$($_[1])"
    New-Item -ItemType Directory -Force -Path $folder_path
    Copy-Item -Path ".\LICENSE" -Destination $folder_path -Force
    Move-Item -Path ".\build\$($_[0])" -Destination $folder_path -Force
}
