hook global BufCreate .+\.qrc %{
    set-option buffer filetype qrc
}

hook global WinSetOption filetype=qrc %{
    require-module qrc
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
