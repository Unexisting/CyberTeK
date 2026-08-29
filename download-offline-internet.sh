#!/usr/bin/env bash
set -euo pipefail

DEST="/library/zims/content"

usage() {
  cat <<'USAGE'
Usage:
  sudo ./download-offline-internet.sh [full|top|simple|starter|reference|resilience|tech|books]

Options:
  full     Full English Wikipedia with images, about 118 GB. Default.
  top      Best of English Wikipedia with images, about 8 GB.
  simple   Simple English Wikipedia with images, about 3.3 GB.
  starter  Smaller useful set: top Wikipedia + Wiktionary + Wikibooks + medical + PhET.
  reference Adds dictionary, books, courses, quotes, source texts, medical, repairs, PhET.
  resilience Adds practical self-reliance, food, water, repair, medicine, science, engineering.
  tech     Adds Stack Overflow, Ask Ubuntu, and Python docs.
  books    Adds the full Project Gutenberg library, about 206 GB.

After download, the script rebuilds Kiwix and refreshes IIAB menus.
USAGE
}

need_root() {
  if [ "$(id -u)" -ne 0 ]; then
    echo "Run this with sudo:"
    echo "  sudo ./download-offline-internet.sh ${1:-full}"
    exit 1
  fi
}

download_zim() {
  local url="$1"
  local file="${url##*/}"

  echo
  echo "Downloading: $file"
  echo "From: $url"
  wget --continue --tries=0 --timeout=30 --directory-prefix="$DEST" "$url"
}

finish_iiab() {
  echo
  echo "Rebuilding Kiwix library..."
  iiab-make-kiwix-lib

  echo
  echo "Refreshing IIAB menus..."
  iiab-update-menus || true

  echo
  echo "Done. Open http://box.lan/kiwix or refresh http://box.lan"
}

main() {
  local choice="${1:-full}"

  case "$choice" in
    -h|--help|help)
      usage
      exit 0
      ;;
  esac

  need_root "$choice"
  mkdir -p "$DEST"

  case "$choice" in
    full)
      download_zim "https://lb.download.kiwix.org/zim/wikipedia/wikipedia_en_all_maxi_2026-02.zim"
      ;;
    top)
      download_zim "https://lb.download.kiwix.org/zim/wikipedia/wikipedia_en_top_maxi_2026-06.zim"
      ;;
    simple)
      download_zim "https://lb.download.kiwix.org/zim/wikipedia/wikipedia_en_simple_all_maxi_2026-05.zim"
      ;;
    starter)
      download_zim "https://lb.download.kiwix.org/zim/wikipedia/wikipedia_en_top_maxi_2026-06.zim"
      download_zim "https://lb.download.kiwix.org/zim/wiktionary/wiktionary_en_all_nopic_2026-05.zim"
      download_zim "https://lb.download.kiwix.org/zim/wikibooks/wikibooks_en_all_maxi_2026-04.zim"
      download_zim "https://lb.download.kiwix.org/zim/other/mdwiki_en_all_maxi_2025-11.zim"
      download_zim "https://lb.download.kiwix.org/zim/phet/phet_en_all_2026-05.zim"
      ;;
    reference)
      download_zim "https://lb.download.kiwix.org/zim/wiktionary/wiktionary_en_all_nopic_2026-05.zim"
      download_zim "https://lb.download.kiwix.org/zim/wikibooks/wikibooks_en_all_maxi_2026-04.zim"
      download_zim "https://lb.download.kiwix.org/zim/wikiversity/wikiversity_en_all_maxi_2026-05.zim"
      download_zim "https://lb.download.kiwix.org/zim/wikiquote/wikiquote_en_all_maxi_2026-04.zim"
      download_zim "https://lb.download.kiwix.org/zim/wikisource/wikisource_en_all_maxi_2026-05.zim"
      download_zim "https://lb.download.kiwix.org/zim/other/mdwiki_en_all_maxi_2025-11.zim"
      download_zim "https://lb.download.kiwix.org/zim/phet/phet_en_all_2026-05.zim"
      download_zim "https://lb.download.kiwix.org/zim/ifixit/ifixit_en_all_2025-12.zim"
      ;;
    resilience)
      download_zim "https://lb.download.kiwix.org/zim/videos/lrnselfreliance_en_all_2026-03.zim"
      download_zim "https://lb.download.kiwix.org/zim/other/trueprepper.com_en_all_2026-05.zim"
      download_zim "https://lb.download.kiwix.org/zim/other/zimgit-food-preparation_en_2025-04.zim"
      download_zim "https://lb.download.kiwix.org/zim/other/zimgit-water_en_2024-08.zim"
      download_zim "https://lb.download.kiwix.org/zim/ifixit/ifixit_en_all_2025-12.zim"
      download_zim "https://lb.download.kiwix.org/zim/other/mdwiki_en_all_maxi_2025-11.zim"
      download_zim "https://lb.download.kiwix.org/zim/libretexts/libretexts.org_en_med_2025-01.zim"
      download_zim "https://lb.download.kiwix.org/zim/libretexts/libretexts.org_en_eng_2025-01.zim"
      download_zim "https://lb.download.kiwix.org/zim/libretexts/libretexts.org_en_chem_2025-01.zim"
      download_zim "https://lb.download.kiwix.org/zim/libretexts/libretexts.org_en_bio_2025-01.zim"
      download_zim "https://lb.download.kiwix.org/zim/libretexts/libretexts.org_en_phys_2026-01.zim"
      download_zim "https://lb.download.kiwix.org/zim/libretexts/libretexts.org_en_math_2026-01.zim"
      download_zim "https://lb.download.kiwix.org/zim/phet/phet_en_all_2026-05.zim"
      download_zim "https://lb.download.kiwix.org/zim/stack_exchange/electronics.stackexchange.com_en_all_2026-02.zim"
      download_zim "https://lb.download.kiwix.org/zim/stack_exchange/engineering.stackexchange.com_en_all_2026-02.zim"
      download_zim "https://lb.download.kiwix.org/zim/stack_exchange/mechanics.stackexchange.com_en_all_2026-02.zim"
      download_zim "https://lb.download.kiwix.org/zim/stack_exchange/gardening.stackexchange.com_en_all_2026-02.zim"
      download_zim "https://lb.download.kiwix.org/zim/stack_exchange/woodworking.stackexchange.com_en_all_2026-02.zim"
      ;;
    tech)
      download_zim "https://lb.download.kiwix.org/zim/stack_exchange/stackoverflow.com_en_all_2023-11.zim"
      download_zim "https://lb.download.kiwix.org/zim/stack_exchange/askubuntu.com_en_all_2025-12.zim"
      download_zim "https://lb.download.kiwix.org/zim/devdocs/devdocs_en_python_2026-05.zim"
      ;;
    books)
      download_zim "https://lb.download.kiwix.org/zim/gutenberg/gutenberg_en_all_2025-11.zim"
      ;;
    *)
      echo "Unknown option: $choice"
      usage
      exit 2
      ;;
  esac

  finish_iiab
}

main "$@"
