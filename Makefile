.PHONY: serve content commit-and-deploy theme-update clean lint

serve:
	@# hugo server -D
	hugo server --disableFastRender --bind=0.0.0.0 --baseURL=http://0.0.0.0:1313 -D

content:
	@echo Try any of the following -
	@echo hugo new content content/posts/filename.md
	@echo hugo new content content/posts/dirname/index.md
	@echo hugo new content content/page.md

push-and-deploy: clean
	git switch main # ensure on main branch
	git push origin main
	# wait for actions to complete and publish to gh-pages branch

theme-update:
	hugo mod get -u

clean:
	rm -rf public resources/ &2>/dev/null
	# delete public and generated resources folder if there, it will be generated on the actions.

lint-full:
	# vale sync
	fd --full-path './content' -e md  | xargs vale

lint:
	vale $(f)

webp:
	@command -v magick >/dev/null || { echo "magick not found (install ImageMagick 7)"; exit 1; }
	@command -v exiftool >/dev/null || { echo "exiftool not found (install perl-image-exiftool / exiftool)"; exit 1; }
	@fd -e jpg -e jpeg -e png -e heic . content | while read -r f; do \
		out="$${f%.*}.webp"; \
		if [ -f "$$out" ]; then echo "skip    $$f (webp exists)"; continue; fi; \
		echo "convert $$f"; \
		magick "$$f" -quality $(or $(q),80) "$$out" \
			&& exiftool -overwrite_original -all= "$$out" \
			&& rm "$$f" \
			&& fd -e md . content -X sed -i "s|$$(basename "$$f")|$$(basename "$$out")|g"; \
	done

ts:
	date --rfc-3339 seconds | sed -e 's/ /T/'

wnum:
	date  +'%F -> W%V of ISO year %G (day %j/365)'
	@# for specific date
	@# date -d'2026-12-29' +'%F -> W%V of ISO year %G (day %j/365)'

help:
	@echo "make serve           - Run the local hugo server in draft mode"
	@echo "make content         - Create a new content file"
	@echo "make push-and-deploy - Push final committed code to Github for deployment"
	@echo "make theme-update    - Update theme with hugo submodule"
	@echo "make clean           - Clean the public folder and resources generated folders"
	@echo "make lint-full       - Run Vale with defined settings for linting in all dirs"
	@echo "make lint f=file.md  - Run Vale with defined settings for linting the file specfied"
	@echo "make webp            - Convert jpg/png in content/ to webp (optional q=80), strip exif data, update markdown refs"
	@echo "make ts              - Emit current timestamp in the format Hugo expects in frontmatter"
	@echo "make wnum            - What is the current ISO week number"
	@echo "make help            - Display this help message"
