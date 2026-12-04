#requires -Version 7.0
[CmdletBinding()]
param([string]$ProfileReadme)

$ErrorActionPreference = "Stop"
if ($ProfileReadme) {
    $ProfileReadme = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ProfileReadme)
}
$siteRoot = Split-Path -Parent $PSScriptRoot
$siteData = Get-Content -LiteralPath (Join-Path $siteRoot "content/home.json") -Raw | ConvertFrom-Json
$template = Get-Content -LiteralPath (Join-Path $siteRoot "templates/page.html") -Raw

function Encode([string]$Text) {
    [System.Net.WebUtility]::HtmlEncode($Text)
}

function Render-Markdown([string]$Markdown) {
    $html = (ConvertFrom-Markdown -InputObject $Markdown).Html
    $html.Replace(":heart:", "&#10084;&#65039;").Replace(":star2:", "&#127775;").Replace(":star:", "&#11088;")
}

function Render-Lyrics([string]$Text) {
    $lines = $Text -split "`n"
    if ($lines.Count % 2 -ne 0) { throw "Lyrics must contain English/Chinese line pairs." }
    $pairs = for ($line = 0; $line -lt $lines.Count; $line += 2) {
        '<span class="lyric-pair"><span lang="en">' + (Encode $lines[$line]) +
            '</span><span class="lyric-translation" lang="zh-CN">' + (Encode $lines[$line + 1]) + '</span></span>'
    }
    $pairs -join "`n"
}

function Render-Page([string]$Title, [string]$Description, [string]$Slug, [string]$Body) {
    $links = [System.Collections.Generic.List[string]]::new()
    $homeCurrent = if ($Slug -eq "index") { ' aria-current="page"' } else { "" }
    $links.Add("<a href=`"index.html`"$homeCurrent>Home</a>")
    $labels = @{ about = "About"; skills = "Skills"; directions = "Directions"; work = "Work"; research = "Projects"; publications = "Papers" }
    foreach ($section in $siteData.sections) {
        $current = if ($Slug -eq $section.slug) { ' aria-current="page"' } else { "" }
        $links.Add("<a href=`"$($section.slug).html`"$current title=`"$(Encode $section.title)`">$($labels[$section.slug])</a>")
    }
    $links.Add('<a href="index.html#contact">Contact</a>')
    $template.Replace("{{TITLE}}", (Encode $Title)).
        Replace("{{DESCRIPTION}}", (Encode $Description)).
        Replace("{{NAV}}", ($links -join "`n                ")).
        Replace("{{CONTENT}}", $Body)
}

function Write-Lf([string]$Path, [string]$Text) {
    $normalized = ($Text -replace "\r\n?", "`n").TrimEnd("`n") + "`n"
    [System.IO.File]::WriteAllText($Path, $normalized, [System.Text.UTF8Encoding]::new($false))
}

# Render all source files before replacing any generated pages.
$outputs = [ordered]@{}
$cards = [System.Collections.Generic.List[string]]::new()
$readme = [System.Collections.Generic.List[string]]::new()
$introLines = $siteData.introDark -split "`n"
$readmePairs = for ($line = 0; $line -lt $introLines.Count; $line += 2) {
    $introLines[$line] + "<br>`n" + $introLines[$line + 1]
}
$readmeIntro = $readmePairs -join "`n`n"
$readme.Add("# $($siteData.name) 👋`n`n[Visit my website ↗]($($siteData.url))`n`n$($siteData.identity)`n`n$readmeIntro`n`n**$($siteData.signature)**")
$index = 0
foreach ($section in $siteData.sections) {
    $index++
    $slug = $section.slug
    if ($slug -notmatch '^[a-z][a-z0-9-]*$') { throw "Invalid page slug: $slug" }
    $source = Get-Content -LiteralPath (Join-Path $siteRoot "content/$slug.md") -Raw
    $fragment = Render-Markdown $source
    $title = Encode $section.title
    $description = Encode $section.description
    $linkLabel = Encode $section.linkLabel
    $bullets = ($section.bullets | ForEach-Object { "<li>$(Encode $_)</li>" }) -join "`n"
    $number = "{0:D2}" -f $index
    $cards.Add(@"
<section class="overview-card" aria-labelledby="$slug-title">
    <div class="card-top"><span class="card-number">$number /</span><span class="card-emoji" aria-hidden="true">$($section.emoji)</span></div>
    <h3 id="$slug-title"><a href="$slug.html">$title</a></h3>
    <p class="card-description">$description</p>
    <ul>$bullets</ul>
    <a class="detail-link" href="$slug.html">$linkLabel <span aria-hidden="true">&#8599;</span></a>
</section>
"@)
    $readme.Add("## $($section.emoji) $($section.title)`n`n$($section.description)`n`n" +
        (($section.bullets | ForEach-Object { "* $_" }) -join "`n") +
        "`n`n[$($section.linkLabel)]($($siteData.url)/$slug.html)")

    $tocLinks = foreach ($heading in [regex]::Matches($fragment, '<h[23] id="([^"]+)">(.*?)</h[23]>')) {
        $label = [regex]::Replace($heading.Groups[2].Value, '<[^>]+>', '')
        "<a href=`"#$($heading.Groups[1].Value)`">$label</a>"
    }
    $toc = if ($tocLinks) {
        '<aside class="page-toc" aria-label="On this page"><p>On this page</p>' + ($tocLinks -join "`n") + '</aside>'
    } else {
        '<aside class="page-toc" aria-label="Related pages"><p>Explore</p><a href="index.html">Overview</a><a href="index.html#contact">Contact</a></aside>'
    }
    $body = @"
<div class="breadcrumb"><a href="index.html">Home</a><span aria-hidden="true">/</span><span>$title</span></div>
<header class="page-heading">
    <p class="eyebrow">$number / $($section.emoji)</p>
    <h1>$title</h1>
    <p>$description</p>
</header>
<div class="detail-layout detail-$slug">
    $toc
    <article class="prose" aria-label="$title">
        $fragment
        <div class="page-bottom"><a href="index.html">Back to overview</a><a href="index.html#contact">Contact</a></div>
    </article>
</div>
"@
    $outputs["$slug.html"] = Render-Page $section.title $section.description $slug $body
}

$contactSource = Get-Content -LiteralPath (Join-Path $siteRoot "content/contact.md") -Raw
$contactHtml = Render-Markdown $contactSource
$readme.Add("## 💬 Contact me`n`n$($contactSource.Trim())")
$homeBody = @"
<header class="hero">
    <div class="hero-copy">
    <p class="eyebrow">$(Encode $siteData.identity)</p>
    <h1>$(Encode $siteData.name)</h1>
    <p class="intro lyrics-light">$(Render-Lyrics $siteData.intro)</p>
    <p class="intro lyrics-dark">$(Render-Lyrics $siteData.introDark)</p>
    <p class="signature" lang="zh-CN">$(Encode $siteData.signature)</p>
    <div class="hero-actions"><a href="#overview">Explore my work &#8595;</a><a href="index.html#contact">Get in touch &#8599;</a></div>
    </div>
    <aside class="album-exhibit" aria-label="Favorite Pink Floyd albums">
        <figure class="album-variant album-light">
            <a href="https://www.pinkfloyd.com/albums/wish-you-were-here/" aria-label="Wish You Were Here on the official Pink Floyd website">
                <img src="assets/images/wish-you-were-here.webp" width="640" height="640" alt="Wish You Were Here album cover: two men shaking hands, one on fire." decoding="async">
            </a>
            <figcaption><span class="album-artist">Pink Floyd</span><a href="https://www.pinkfloyd.com/albums/wish-you-were-here/">Wish You Were Here</a></figcaption>
        </figure>
        <figure class="album-variant album-dark">
            <a href="https://www.pinkfloyd.com/albums/the-dark-side-of-the-moon/" aria-label="The Dark Side of the Moon on the official Pink Floyd website">
                <img src="assets/images/the-dark-side-of-the-moon.webp" width="640" height="640" alt="The Dark Side of the Moon album cover: a prism dispersing white light into a rainbow." decoding="async">
            </a>
            <figcaption><span class="album-artist">Pink Floyd</span><a href="https://www.pinkfloyd.com/albums/the-dark-side-of-the-moon/">The Dark Side of the Moon</a></figcaption>
        </figure>
    </aside>
</header>
<section id="overview" aria-labelledby="overview-title">
    <div class="section-heading"><h2 id="overview-title">Overview</h2><span>Six sections. One ongoing exploration.</span></div>
    <div class="overview-grid">$($cards -join "`n")</div>
</section>
<section class="contact" id="contact" aria-labelledby="contact-title">
    <h2 id="contact-title">💬 Contact me</h2>
    $contactHtml
</section>
"@
$outputs["index.html"] = Render-Page "Home" $siteData.description "index" $homeBody
if ($ProfileReadme -and -not (Test-Path -LiteralPath (Split-Path -Parent $ProfileReadme))) {
    throw "Profile repository not found: $ProfileReadme"
}
foreach ($file in $outputs.Keys) { Write-Lf (Join-Path $siteRoot $file) $outputs[$file] }
if ($ProfileReadme) { Write-Lf $ProfileReadme ($readme -join "`n`n") }
Write-Output "Built $($outputs.Count) pages from content/. Shared styles and theme: assets/."
if ($ProfileReadme) { Write-Output "Synchronized GitHub profile: $ProfileReadme" }
