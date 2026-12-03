#!/bin/sh
# Renders the review set for marketing/char_builder/ (stills 1280x720, contact sheets, side-by-sides).
#   tools/charbuilder/evidence.sh [orren|monarch|elin|ages ...]      (all when no name is given)
cd "$(dirname "$0")/../.." || exit 1
M=marketing/char_builder
T="${TMPDIR:-/tmp}/cb_evidence.$$"
mkdir -p "$M" "$T"
ST=tools/charbuilder/stage.sh
sheet() { # sheet <out> <cols> <files...>
	out="$1"; cols="$2"; shift 2
	n=$#; rows=$(( (n + cols - 1) / cols ))
	args=""; for f in "$@"; do args="$args -i $f"; done
	# shellcheck disable=SC2086
	ffmpeg -y -loglevel error $args -filter_complex "concat=n=$n:v=1:a=0,scale=640:-1,tile=${cols}x${rows}" -frames:v 1 "$out"
}
one() { # one <id> <current model> <concept image> <concept crop w:h:x:y>
	id="$1"; old="$2"; concept="$3"; crop="$4"
	$ST shots "$T/$id" 1.0,1.1,1.2,1.3,1.4,1.5,1.6,1.7,1.8 --char="$id" --noblink --views=face,face_q3,face_side,bust,full,q3,side,q3b,back
	cp "$T/$id/00_face.png" "$M/${id}_face.png"; cp "$T/$id/03_bust.png" "$M/${id}_bust.png"; cp "$T/$id/04_full.png" "$M/${id}_full.png"
	sheet "$M/${id}_closeups.png" 3 "$T/$id/00_face.png" "$T/$id/01_face_q3.png" "$T/$id/02_face_side.png"
	sheet "$M/${id}_turntable.png" 5 "$T/$id/04_full.png" "$T/$id/05_q3.png" "$T/$id/06_side.png" "$T/$id/07_q3b.png" "$T/$id/08_back.png"
	$ST shots "$T/${id}_x" 1.5,2.3,3.1,3.9 --char="$id" --views=face --noblink --exprs=warm,stern,concern,surprise
	sheet "$M/${id}_expressions.png" 4 "$T/${id}_x"/0*.png
	$ST shots "$T/${id}_l" 1.0,1.2 --char="$id" --lod=1 --noblink --views=full,bust; sheet "$M/${id}_lod1.png" 2 "$T/${id}_l/00_full.png" "$T/${id}_l/01_bust.png"
	$ST shots "$T/${id}_c" 1.0,1.2 --char="$id" --mode=compare --old="$old" --noblink --views=full,bust
	cp "$T/${id}_c/00_full.png" "$M/${id}_vs_current_full.png"; cp "$T/${id}_c/01_bust.png" "$M/${id}_vs_current_bust.png"
	ffmpeg -y -loglevel error -i "$concept" -i "$M/${id}_bust.png" -filter_complex "[0]crop=$crop,scale=-1:720[a];[1]scale=-1:720[b];[a][b]hstack" -frames:v 1 "$M/${id}_vs_concept.png"
}
want() { [ $# -eq 0 ] && return 0; for a in "$@"; do [ "$a" = "$WHO" ] && return 0; done; return 1; }
WHO=orren; if want "$@"; then
	one orren_40 res://assets/models/merchant_v1.glb marketing/concepts_r1/img/05_c6_orren_b.jpg 800:750:1120:0
	$ST shots "$T/ol" 2.2,2.9,3.6,4.6,5.4 --char=orren_40 --mode=lamphouse --say=orren_intro_01 --key=1.0 --views=bust,face,face_q3,full,bust
	cp "$T/ol/03_full.png" "$M/orren_lamphouse_wide.png"; sheet "$M/orren_lamphouse_speaking.png" 2 "$T/ol/00_bust.png" "$T/ol/01_face.png" "$T/ol/02_face_q3.png" "$T/ol/04_bust.png"
fi
WHO=ages; if want "$@"; then
	$ST shots "$T/ages" 1.0,1.2 --mode=ages --chars=orren_18,orren_40,orren_64 --noblink --views=face,bust
	cp "$T/ages/00_face.png" "$M/orren_ages_faces.png"; cp "$T/ages/01_bust.png" "$M/orren_ages_busts.png"
	# the concept sheet shows Orren old: the 64 variant is the fair comparison
	$ST shots "$T/o64" 1.0 --char=orren_64 --noblink --views=bust
	ffmpeg -y -loglevel error -i marketing/concepts_r1/img/05_c6_orren_b.jpg -i "$T/o64/00_bust.png" -filter_complex "[0]crop=800:750:1120:0,scale=-1:720[a];[1]scale=-1:720[b];[a][b]hstack" -frames:v 1 "$M/orren_64_vs_concept.png"
fi
WHO=monarch; if want "$@"; then
	one monarch res://assets/models/forgotten_monarch.glb marketing/concepts_r1/img/02_c1_monarch_b.jpg 800:750:1120:0
	$ST shots "$T/mh" 1.9,2.7,3.5,4.2 --char=monarch --mode=hall --say=monarch_intro_01 --expr=cold --views=bust,face,face_q3,full
	cp "$T/mh/03_full.png" "$M/monarch_hall_wide.png"; sheet "$M/monarch_hall_speaking.png" 3 "$T/mh/00_bust.png" "$T/mh/01_face.png" "$T/mh/02_face_q3.png"
fi
WHO=elin; if want "$@"; then
	one elin res://assets/models/knight_f_v3.glb marketing/concepts_r1/img/11_c4_elin_b.jpg 800:750:1120:0
	$ST shots "$T/ec" 1.0,3.0,7.45,8.7,9.95,12.3,13.4,15.8,17.0,18.3 --char=elin --mode=combat --views=full,q3,full,q3,full,q3,full,full,side,full
	sheet "$M/elin_combat_sheet.png" 5 "$T/ec"/0*.png
fi
echo "evidence written to $M"
