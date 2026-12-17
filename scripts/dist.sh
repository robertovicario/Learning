#!/usr/bin/env bash

# =========================
# Methods
# =========================

dist() (

    # Operations
    printer -start "Generating the notes..."
    local metadata_file=metadata/main.yaml
    local front_pdf=dist/front.pdf titlepage=false
    local bibtex filename work_dir f
    local -a files=()

    # Metadata
    source .venv/bin/activate
    filename=$(python scripts/metadata.py "$metadata_file")
    case "$filename" in
        [Ff][Rr][Oo][Nn][Tt].pdf|[Cc][Oo][Nn][Tt][Ee][Nn][Tt].pdf)
            printer -error "The output filename collides with front.pdf or content.pdf"
            exit 1
            ;;
    esac

    # CITATION.cff
    jinja2 metadata/CITATION.cff.j2 "$metadata_file" \
        --format=yaml --strict --trim-blocks -o CITATION.cff
    cffconvert --infile CITATION.cff --validate

    # README.md
    bibtex=$(
        export GEM_HOME="$VIRTUAL_ENV/gems"
        export GEM_PATH="$GEM_HOME"
        export GEM_SPEC_CACHE="$VIRTUAL_ENV/gem-spec-cache"
        if ! gem list --installed --exact cff --version 1.3.0 >/dev/null; then
            gem install cff --version 1.3.0 --no-document >&2 || exit
        fi
        ruby scripts/cff.rb CITATION.cff
    )
    jinja2 metadata/README.md.j2 "$metadata_file" \
        --format=yaml --strict --trim-blocks -D "bibtex=$bibtex" \
        -D "pdf_filename=$filename" -o README.md

    # Pandoc
    mkdir -p -- dist
    work_dir=$(mktemp -d dist/.build.XXXXXX)
    trap 'rm -rf -- "$work_dir"' EXIT
    if [[ ! -f "$front_pdf" ]]; then
        titlepage=true
    fi
    jinja2 metadata/__metadata__.yml.j2 "$metadata_file" \
        --format=yaml --strict --trim-blocks -D "titlepage=$titlepage" -o "$work_dir/__metadata__.yml"
    deactivate
    while IFS= read -r f; do
        files+=("$f")
    done < <(printf "%s\n" md/*.md | sort -V)
    pandoc "${files[@]}" \
        -o "$work_dir/content.pdf" \
        --metadata-file="$work_dir/__metadata__.yml" \
        --from=markdown \
        --template=pandoc-latex-template/template-multi-file/eisvogel.latex \
        --pdf-engine=xelatex \
        --filter=pandoc-latex-environment \
        --syntax-highlighting=idiomatic

    # PDF
    if [[ "$titlepage" == false ]]; then
        pdfunite "$front_pdf" "$work_dir/content.pdf" "$work_dir/combined.pdf"
    else
        # Pandoc already included the cover in the final document.
        cp -- "$work_dir/content.pdf" "$work_dir/combined.pdf"
        pdfseparate -f 1 -l 1 "$work_dir/combined.pdf" "$work_dir/front-%d.pdf"
        pdftoppm -singlefile -png "$work_dir/front-1.pdf" "$work_dir/front"
        mkdir -p docs/theme
        mv -f -- "$work_dir/front.png" docs/theme/front.png
        mv -- "$work_dir/front-1.pdf" "$front_pdf"
    fi
    mv -f -- "$work_dir/content.pdf" dist/content.pdf
    mv -f -- "$work_dir/combined.pdf" "dist/$filename"
    mv -f -- "$work_dir/__metadata__.yml" md/__metadata__.yml
    if [[ ! dist/Notes.pdf -ef "dist/$filename" ]]; then
        rm -f -- dist/content.pdf
        rm -f -- dist/Notes.pdf
    fi
    if command -v open >/dev/null 2>&1; then
        open dist/ 2>/dev/null || true
    fi

    # Handler
    handler 0
)

# -------------------------
