# 坦克大战 - GitHub 自动推送脚本
Write-Host "=== 坦克大战 GitHub 推送工具 ===" -ForegroundColor Green

# 检查 git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "错误: 未找到 git，请先安装 Git" -ForegroundColor Red
    exit 1
}

# 获取 GitHub 信息
$githubUser = Read-Host "请输入你的 GitHub 用户名"
$token = Read-Host "请输入你的 GitHub Personal Access Token (输入时不显示)" -AsSecureString

# 将 SecureString 转为明文（仅用于API调用）
$BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($token)
$tokenPlain = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)

$repoName = "tank-battle"

Write-Host "正在 GitHub 上创建仓库 '$repoName'..." -ForegroundColor Yellow

# 调用 GitHub API 创建仓库
$headers = @{
    Authorization = "token $tokenPlain"
    Accept = "application/vnd.github.v3+json"
}
$body = @{
    name = $repoName
    description = "HTML5 坦克大战游戏"
    private = $false
    auto_init = $false
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Method POST -Headers $headers -Body $body -ContentType "application/json"
    Write-Host "仓库创建成功! URL: $($response.html_url)" -ForegroundColor Green
} catch {
    Write-Host "创建仓库失败: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "可能的原因：" -ForegroundColor Yellow
    Write-Host "1. Token 无效或已过期" -ForegroundColor Yellow
    Write-Host "2. 仓库名 '$repoName' 已存在" -ForegroundColor Yellow
    Write-Host "3. 没有网络连接" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "如果你没有 Token，按下面步骤获取：" -ForegroundColor Cyan
    Write-Host "1. 打开 https://github.com/settings/tokens" -ForegroundColor Cyan
    Write-Host "2. 点击 'Generate new token (classic)'" -ForegroundColor Cyan
    Write-Host "3. 勾选 'repo' 权限" -ForegroundColor Cyan
    Write-Host "4. 生成并复制 Token" -ForegroundColor Cyan
    exit 1
}

# 设置远程仓库并推送
Write-Host "正在推送代码..." -ForegroundColor Yellow

$remoteUrl = "https://$tokenPlain@github.com/$githubUser/$repoName.git"

git remote remove origin 2>$null
git remote add origin "https://github.com/$githubUser/$repoName.git"

# 推送
try {
    git push -u $remoteUrl master
    if ($LASTEXITCODE -ne 0) {
        git push -u $remoteUrl main
    }
    Write-Host ""
    Write-Host "推送成功!" -ForegroundColor Green
    Write-Host "仓库地址: https://github.com/$githubUser/$repoName" -ForegroundColor Cyan
} catch {
    Write-Host "推送失败: $_" -ForegroundColor Red
}

# 清理 token 变量
$tokenPlain = $null
Remove-Variable tokenPlain -ErrorAction SilentlyContinue
