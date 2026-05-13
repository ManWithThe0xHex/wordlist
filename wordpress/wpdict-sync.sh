#/bin/bash

banner(){
    echo """
╔══════════════════════════════╗
║         wpdict-sync          ║
║   WordPress dict updater     ║
║                              ║
║     by @ManWithThe0xHex      ║
╚══════════════════════════════╝
"""
}

info_log(){
    wordlist=$1
    entries=$2
    echo "[+] Downloaded $wordlist: $entries new entries found"
}

wp-wordlist()
{
    option="$1"
    if [[ "$option" == *"plugin"* ]]; then
        curl -s https://plugins.svn.wordpress.org/ | tail -n +5 | sed -e 's/<[^>]*>//g' -e 's/\///' -e 's/ \+//gp' | grep -v "Powered by Apache" | sort -u
    elif [[ "$option" == *"theme"* ]]; then
     curl -s https://themes.svn.wordpress.org/ | tail -n +5 | sed -e 's/<[^>]*>//g' -e 's/\///' -e 's/ \+//gp' | grep -v "Powered by Apache" | sort -u
    fi
}

new_entries(){
    wordlist=$1
    entries=$(diff -u "$wordlist.bk.txt" "$wordlist.txt" | grep '^+[a-zA-Z0-9]' | cut -b 2- | wc -l)
    if [[ "$entries" -gt 0 ]]; then
        diff -u "$wordlist.bk.txt" "$wordlist.txt" | grep '^+[a-zA-Z0-9]' | cut -b 2- > "new-$wordlist.txt"
    fi

    echo "$entries"
}

download(){
    wordlist=$1
    entries=0
    echo "[+] Downloading $wordlist"
    if [ -f "$wordlist.txt" ]; then
        mv "$wordlist.txt" "$wordlist.bk.txt"
        wp-wordlist "$wordlist" > "$wordlist.txt"
        entries=$(new_entries "$wordlist")
        rm "$wordlist.bk.txt"
    else
        wp-wordlist "$wordlist" > "$wordlist.txt"
    fi
    
    info_log $wordlist $entries
}

banner
download "plugins"
download "themes"
