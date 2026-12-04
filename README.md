# onbigion13 霁天

霁天的个人主页: https://onbigion13.github.io

This is a static, multipage website. `index.html` provides the overview; six detail pages cover the profile, skills, research directions, work, projects, and publications.

## Editing Content

* `content/home.json`: shared summaries and links for the website homepage and GitHub profile.
* `content/about.md`, `skills.md`, `directions.md`, `work.md`, `research.md`, `publications.md`: full detail content.
* `content/contact.md`: shared contact information.
* `templates/page.html`: common navigation, page structure, and footer.
* `assets/site.css` and `assets/theme.js`: shared light/dark themes and responsive styles.

Edit these source files, then build with PowerShell 7:

```powershell
pwsh -File scripts/build.ps1
```

When both repositories are siblings, build the website and synchronize the GitHub profile overview:

```powershell
pwsh -File scripts/build.ps1 -ProfileReadme ../onbigion13/README.md
```

The parent directory's `sync-homepages.ps1` is a shortcut for this command.

Generated HTML and the profile README should be reviewed and committed in their respective repositories. Do not edit generated pages directly: the next build replaces them. All output uses UTF-8 and LF. No package installation or server-side runtime is required for hosting; GitHub Pages serves the generated HTML directly.

## Content Conventions

Use English headings, research directions, and interface labels. Keep the Chinese signature and Chinese nicknames unchanged. Preserve full publication citations, bold author and venue names, and research-field categories. Keep current employer names and locations anonymized.
