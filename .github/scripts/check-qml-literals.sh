#!/usr/bin/env bash
# Fails when a QML file of the application shows a literal text that is not marked for translation.
# Usage: check-qml-literals.sh [<file or directory>...]   (default: code/app/qml)
#
# Checked: text properties (text, title, label, ToolTip.text...) and sentences returned by functions, on the line that
# holds the literal. Not reported: qsTr(...), compared values, markup, texts without two letters in a row, and the
# lines ending with "// notr" (product names, codes...).
set -euo pipefail

if [ "$#" -eq 0 ]; then
    cd "$(dirname "$0")/../.."
    set -- code/app/qml
fi

mapfile -t files < <(find "$@" -type f -name '*.qml' | sort)
if [ "${#files[@]}" -eq 0 ]; then
    echo "No QML file in: $*" >&2
    exit 2
fi

# shellcheck disable=SC2016 # Perl variables
perl -CSD -Mutf8 -ne '
    BEGIN {
        $string = qr/"(?:[^"\\]|\\.)*"/;
        $property = qr/(?:text|title|description|label|navLabel|hint|note|placeholder|placeholderText|ToolTip\.text|tip|linkText|createLabel|badge|meta|unavailableReason|detail|which|options)/;
    }
    my $line = $_;
    unless ($line =~ m{//\s*notr\s*$} || $line =~ m{^\s*//}) {
        my $shown = $line =~ /^\s*(?:(?:readonly\s+)?property\s+string\s+)?$property\s*:/
                 || $line =~ /\.(?:title|text)\s*=\s/;
        my $returned = $line =~ /\breturn\b/;
        if ($shown || $returned) {
            my $rest = $line;
            $rest =~ s/\bqsTr\(\s*$string(?:\s*,\s*$string)?//g;                                   # translated
            $rest =~ s/[!=]==?\s*$string//g;                                                       # compared
            $rest =~ s/\.(?:toString|replace|split|join|indexOf|includes|startsWith)\([^()]*\)//g; # string handling
            $rest =~ s/\bformat(?:Date|Time|DateTime)\([^()]*\)//g;                                # formats
            while ($rest =~ /($string)/g) {
                my $text = substr($1, 1, -1);
                $text =~ s/\\"/\x27/g;
                $text =~ s/<[^>]*>?//g;     # markup, whole or opened
                $text =~ s/^[^<]*\x27>//;   # markup, end of a tag
                $text =~ s/&\w+;//g;
                next unless $text =~ /\p{L}{2}/;
                # A function also returns keys ("upToDate"): only sentences and capitalized words are texts
                next if !$shown && $text !~ /\p{L}\s|\s\p{L}|^\p{Lu}\p{Ll}/;
                print "$ARGV:$.: not marked for translation: \"$text\"\n";
                $found = 1;
            }
        }
    }
    close ARGV if eof; # line numbers per file
    END { $? = 1 if $found }
' "${files[@]}" || {
    echo "Wrap these texts in qsTr(), or end the line with // notr if they must not be translated." >&2
    exit 1
}
