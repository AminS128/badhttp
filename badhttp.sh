#!/bin/bash

mkdir data 2> /dev/null

mkfifo data/link 2> /dev/null

# takes argument and serves that path on 127.0.0.1

server_path="$1"
if [ -z $server_path ]; then
    echo "no path, default to ~/Documents/js"
    server_path="$HOME/Documents/js"
fi



create_send_header(){ # takes the file type as argument
    echo "HTTP/1.1 200 OK
Content-Type: $1; charset=UTF-8
Server: BadHTTP"
}

create_bad_header(){
    echo "HTTP/1.1 418 I'm a teapot
Content-Type: charset=UTF-8
Server: BadHTTP

This server is too simple to handle that request.
"
}

create_notfound(){
    echo "HTTP/1.1 404 Not Found
Content-Type: charset=UTF-8
Server: BadHTTP

404: Not Found"
}
create_toolarge(){
    echo "HTTP/1.1 413 Content Too Large
Content-Type: charset=UTF-8
Server: BadHTTP

413: Content Too Large (>10kB, we live like its 1997)"
}

process() {
    
    local request
    while IFS= read -r input; do
        # echo "read $input" >&2
        request="$request$input\n"
        if [[ $input = "Accept:"* ]] # stop reading after accept, since thats all thats needed
            then
            break
        fi
    done
    getTime >&2
    # echo Received request >&2
    # this takes 30 ms
    first_line="$(echo "$request" | head -n 1)"
    request_type="$(echo "$first_line" | cut -d " " -f 1)"
    if [[ $request_type = "GET" ]]; then
        request_path="$(echo "$first_line" | cut -d " " -f 2)"
        echo "GET for $request_path" >&2
        if [[ $request_path = "/" ]]; then
            request_path="/index.html"
        fi
        if [ -f "$server_path$request_path" ]; then
            if [ $(du -k "$server_path$request_path" | cut -f1) -gt 10 ]; then
                echo "-> File too large" >&2
                create_toolarge
            else
                toSend_content="$(cat "$server_path$request_path")"
                accept_line="$(echo "$request" | grep "Accept:")"
                accept_type="${accept_line%,*}"
                echo $accept_type >&2
                toSend_header="$(create_send_header $accept_type)"
                echo "$toSend_header\n\n\n$toSend_content"
            fi
        else
            echo "-> File not found" >&2
            create_notfound
        fi
    else
        echo "Bad Request" >&2
        create_bad_header
    fi
    getTime >&2
}

getTime() {
    perl -e 'use Time::HiRes; printf "%.9f\n", Time::HiRes::time();' | cut -c 2-
}

rm data/link
mkfifo data/link

while true; do
    # getTime takes 7ms to run
    # getTime
    getTime
    echo Server loop start
    # start up new takes 10 ms
    nc -l 80 < data/link | process > data/link
    echo Server loop end

done
