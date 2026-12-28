hook global BufCreate .+\.qrc %{
    set-option buffer filetype qrc
}

hook global WinSetOption filetype=qrc %{
    require-module qrc

    hook window InsertChar \n -group qrc-indent qrc-indent-on-new-line
    hook window ModeChange pop:insert:.* -group qrc-trim-indent %{ try %{ execute-keys -draft <semicolon> x s ^\h+$ <ret> d } }
    hook -once -always window WinSetOption filetype=.* %{ remove-hooks window python-.+ }
}

hook -group qrc-highlight global WinSetOption filetype=qrc %{
    require-module qrc
    add-highlighter window/qrc ref qrc
    hook -once -always window WinSetOption filetype=.* %{
        remove-highlighter window/qrc
    }
}

provide-module qrc %{

add-highlighter shared/qrc regions
add-highlighter shared/qrc/code default-region group
add-highlighter shared/qrc/string region '"' '"' fill string
add-highlighter shared/qrc/comment region '#' $ fill comment
add-highlighter shared/qrc/code/ regex '\[(\s*(([a-zA-Z0-9_]+)|(!(include|define))))\b' 1:meta
add-highlighter shared/qrc/code/ regex '(\[|\])' 1:meta
add-highlighter shared/qrc/code/ regex '\b(true|false)\b' 0:value
add-highlighter shared/qrc/code/ regex '\b([0-9]*(\.[0-9]*)?)\b' 0:value
add-highlighter shared/qrc/code/ regex '(/([a-z_]+/?)+)' 0:value

}

define-command -hidden qrc-indent-on-new-line %<
    evaluate-commands -draft -itersel %<
        try %{ execute-keys -draft <semicolon> K <a-&> }
        try %{ execute-keys -draft k x s \h+$ <ret> d }
        try %< execute-keys -draft , k x <a-k> \{$ <ret> <a-K> ^\h*# <ret> j <a-gt> >
        try %< execute-keys -draft x <a-k> ^\h*} <ret> gh / } <ret> m <a-S> 1<a-&> >
    >
>
