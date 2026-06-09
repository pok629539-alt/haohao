# GitHub 一键部署脚本
# 使用方法：右键点击此脚本，选择"使用 PowerShell 运行"

param(
    [string]$RepoName = "cuihao-portfolio",
    [string]$GitHubUsername = ""
)

# 颜色定义
function Write-Step { param($msg) Write-Host "`n>>> $msg" -ForegroundColor Cyan }
function Write-Success { param($msg) Write-Host "✓ $msg" -ForegroundColor Green }
function Write-Error { param($msg) Write-Host "✗ $msg" -ForegroundColor Red }

# 获取脚本所在目录
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $scriptDir) {
    $scriptDir = Get-Location
}
Set-Location $scriptDir

Write-Host "========================================" -ForegroundColor Magenta
Write-Host "   GitHub 一键部署脚本 v1.0" -ForegroundColor Magenta
Write-Host "========================================" -ForegroundColor Magenta

# 检查Git是否安装
Write-Step "检查Git环境..."
try {
    $gitVersion = git --version 2>&1
    if ($LASTEXITCODE -ne 0) { throw }
    Write-Success "Git已安装: $gitVersion"
} catch {
    Write-Error "Git未安装，请先安装Git: https://git-scm.com/download/win"
    pause
    exit 1
}

# 检查是否在Git仓库中
$isGitRepo = Test-Path ".git"

if (-not $isGitRepo) {
    Write-Step "初始化Git仓库..."
    
    # 收集用户信息
    if (-not $GitHubUsername) {
        Write-Host "`n请输入您的GitHub用户名:" -ForegroundColor Yellow
        $GitHubUsername = Read-Host
    }
    
    if (-not $RepoName) {
        Write-Host "`n请输入仓库名称 (默认: cuihao-portfolio):" -ForegroundColor Yellow
        $input = Read-Host
        if ($input) { $RepoName = $input }
    }
    
    # 初始化仓库
    git init
    git config user.name $GitHubUsername
    git config user.email "$GitHubUsername@users.noreply.github.com"
    
    # 创建.gitignore
    Write-Step "创建.gitignore..."
    @"
# 忽略文件
node_modules/
.DS_Store
Thumbs.db
*.log
.env
.vscode/
.idea/
"@ | Out-File -FilePath ".gitignore" -Encoding UTF8
    
    # 添加所有文件
    Write-Step "添加文件到Git..."
    git add -A
    
    # 检查是否有文件添加
    $status = git status --short
    if (-not $status) {
        Write-Error "没有文件可以提交"
        pause
        exit 1
    }
    
    # 初始提交
    Write-Step "创建初始提交..."
    git commit -m "Initial commit - 崔昊个人作品集"
    
    Write-Success "Git仓库初始化完成"
} else {
    Write-Success "已是Git仓库"
}

# 显示当前状态
Write-Step "当前仓库状态:"
git status

# 询问是否推送到GitHub
Write-Host "`n========================================" -ForegroundColor Magenta
Write-Host "下一步操作选项:" -ForegroundColor Yellow
Write-Host "  1. 在GitHub上创建新仓库并推送" -ForegroundColor Cyan
Write-Host "  2. 推送到已存在的仓库" -ForegroundColor Cyan
Write-Host "  3. 仅准备本地仓库，稍后手动推送" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Magenta

$choice = Read-Host "请选择 (1/2/3，默认3)"

switch ($choice) {
    "1" {
        Write-Host "`n请按以下步骤操作:" -ForegroundColor Yellow
        Write-Host "1. 打开浏览器访问: https://github.com/new" -ForegroundColor White
        Write-Host "2. 登录GitHub账号" -ForegroundColor White
        Write-Host "3. Repository name输入: $RepoName" -ForegroundColor White
        Write-Host "4. 选择 Private (私有仓库)" -ForegroundColor White
        Write-Host "5. 点击 Create repository" -ForegroundColor White
        Write-Host "`n创建完成后，复制页面上的仓库URL，类似:" -ForegroundColor Yellow
        Write-Host "   https://github.com/您的用户名/$RepoName.git`n" -ForegroundColor Gray
        
        $remoteUrl = Read-Host "请粘贴仓库URL"
        
        if ($remoteUrl) {
            Write-Step "添加远程仓库..."
            git remote add origin $remoteUrl
            
            Write-Step "推送到GitHub..."
            git branch -M main
            git push -u origin main
            
            Write-Success "推送成功！"
            
            # 尝试生成GitHub Pages链接
            if ($GitHubUsername) {
                $baseUrl = "https://$GitHubUsername.github.io"
                if ($RepoName -ne "$GitHubUsername.github.io") {
                    $baseUrl = "$baseUrl/$RepoName"
                }
                Write-Host "`n========================================" -ForegroundColor Green
                Write-Host "部署完成！" -ForegroundColor Green
                Write-Host "您的网站将在几分钟后可通过以下地址访问:" -ForegroundColor Yellow
                Write-Host "$baseUrl" -ForegroundColor Cyan
                Write-Host "========================================`n" -ForegroundColor Green
            }
        }
    }
    "2" {
        Write-Step "推送到已存在的远程仓库..."
        git push -u origin main
        Write-Success "推送成功！"
    }
    default {
        Write-Host "`n本地仓库已准备就绪！" -ForegroundColor Green
        Write-Host "稍后您可以使用以下命令推送:" -ForegroundColor Yellow
        Write-Host "   git remote add origin 您的仓库URL" -ForegroundColor Gray
        Write-Host "   git push -u origin main" -ForegroundColor Gray
    }
}

Write-Host "`n部署脚本执行完成！" -ForegroundColor Magenta
pause
