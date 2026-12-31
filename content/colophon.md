+++
date = '2026-12-14T00:36:00+05:30'
draft = false
title = 'Colophon'
+++

**col·o·phon**  (kŏl′ə-fŏn′, -fən) n.
1. An inscription placed usually at the end of a book, giving facts about its publication.
2. A publisher's emblem or trademark placed usually on the spine or the title page of a book.

For sometime I've tried to make, publish and more importantly, keep my site up-to-date and easy to maintain. I've tried writing platforms like Substack, a few technologies and hosting providers before, but in the end, I've settled on Hugo and simple GitHub Pages, read more on that in this post [here](posts/hugo-and-gh-pages/). Some content here may overlap with that post.

What I now look for, is the end-to-end process of writing to publishing to be as seamless as possible. And more importantly a way to own my posts if I ever want to move stuff around somewhere else.

## Overview

**Static site generator**: This website is made with [Hugo](https://gohugo.io/) with [Blowfish](https://blowfish.page/) theme set with `colorScheme` set to `one-light` in config. I install Blowfish as a [Hugo Module](https://blowfish.page/docs/installation/#install-without-cli).

**Hosting**: This is hosted on [GitHub pages](https://docs.github.com/en/pages) with a custom domain I renew yearly at pretty cheap rate.

**Typography**: Fonts that you see currently are - 

- <span style="font-family: var(--heading);">[Sora](https://fonts.google.com/specimen/Sora), for headings</span>
- <span style="font-family: var(--sans);">[Lato](https://fonts.google.com/specimen/Lato), for body text in sans-serif style</span>
- <span style="font-family: var(--serif);">[Source Serif 4](https://fonts.google.com/specimen/Source+Serif+4), for body text in serif style</span>
- <span style="font-family: var(--mono);">[Open Mono](https://openmono.com/), for monospaced text</span>

## Tools

This section lists some additional tools I am using in my site.

### Make

Let's be honest, I forget how to run this, run that server, how to deploy the new version etc. Hence, I have automated it away in the simplest way possible with [Make](https://www.gnu.org/software/make/) as the build tool.

Here's a peek at all the recipes I make available:

```
make serve           - Run the local hugo server in draft mode 
make content         - Create a new content file 
make push-and-deploy - Push final committed code to Github for deployment 
make theme-update    - Update theme with hugo submodule 
make clean           - Clean the public folder and resources generated folders 
make lint-full       - Run Vale with defined settings for linting in all dirs 
make lint f=file.md  - Run Vale with defined settings for linting the file specfied
make webp            - Convert jpg/png in content/ to webp (optional q=80), deleting originals and updating markdown refs
make help            - Display this help message 
```

### Vale

Coming to the interesting `lint` step above, I am using [Vale](https://docs.vale.sh/) with packages - `proselint`, `write-good`, `alex` and a custom vocabulary config to lint my content directory.

### Images

I try to convert all images that I use on the site into the `webp` format before checking them into Git / serving them up. I am using [ImageMagick](https://imagemagick.org/) locally to do this. 

I have also included the step to remove all GPS / Camera metadata from the images using [Exiftool](https://exiftool.org/).

## Dev tools

**Editor**: For most things personally, as well as this blog, I am using [Zed](https://zed.dev). It has been long since I have opened VSCode for anything. 

Also, I prefer using it with AI features disabled for personal use. At `$WORK` it's a different story.

**Terminal**: [Ghostty](https://ghostty.org) as the terminal emulator currently.

**Prose writing**: For writing prose, I usually spin up [Sublime Text](https://www.sublimetext.com/) with a [custom theme](https://github.com/tonsky/sublime-scheme-writer) and some UI settings modifications from [Tonsky](https://tonsky.me/) to make it look more like [iA Writer](https://ia.net/writer).
