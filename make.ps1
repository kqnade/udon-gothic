# スクリプトファイルがある場所に移動する
Set-Location -Path $PSScriptRoot

# ini から VERSION を取得
$ini = Get-Content .\build.ini
$version = ($ini | Select-String -Pattern "VERSION").ToString().Split("=")[1].Trim()
# 各ファイルを置くフォルダを作成
New-Item -ItemType Directory -Force -Path ".\release_files\"
# ビルドフォルダを削除
Remove-Item -Path .\build -Recurse -Force

# 並列処理内で、処理が重いNerd Fontsのビルドを優先して処理する
$option_and_output_folder = @(
    @("--nerd-font", "NF-"), # ビルド 1:2幅 + Nerd Fonts
    @("--35 --nerd-font", "35NF-"), # ビルド 3:5幅 + Nerd Fonts
    @("--nerd-font --liga", "NFLG-"), # ビルド 1:2幅 + Nerd Fonts + リガチャ
    @("--35 --nerd-font --liga", "35NFLG-"), # ビルド 3:5幅 + Nerd Fonts + リガチャ
    @("", "-"), # ビルド 1:2幅
    @("--35", "35-"), # ビルド 3:5幅
    @("--liga", "LG-"), # ビルド 1:2幅 + リガチャ
    @("--35 --liga", "35LG-"), # ビルド 3:5幅 + リガチャ
    @("--jpdoc", "JPDOC-"), # ビルド 1:2幅 JPDOC版
    @("--35 --jpdoc", "35JPDOC-"), # ビルド 3:5幅 JPDOC版
    @("--hidden-zenkaku-space ", "HS-"), # ビルド 1:2 全角スペース不可視
    @("--hidden-zenkaku-space --35", "35HS-"), # ビルド 3:5 全角スペース不可視
    @("--hidden-zenkaku-space --liga", "HSLG-"), # ビルド 1:2 全角スペース不可視 + リガチャ
    @("--hidden-zenkaku-space --35 --liga", "35HSLG-"), # ビルド 3:5 全角スペース不可視 + リガチャ
    @("--hidden-zenkaku-space --jpdoc", "HSJPDOC-"), # ビルド 1:2 全角スペース不可視 JPDOC版
    @("--hidden-zenkaku-space --35 --jpdoc", "35HSJPDOC-") # ビルド 3:5 全角スペース不可視 JPDOC版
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
    @("UdonGothic*HS*-*.ttf", "UdonGothic_HS_$version"),
    @("UdonGothic*NF*-*.ttf", "UdonGothic_NF_$version"),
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
