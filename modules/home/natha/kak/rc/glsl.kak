hook global BufCreate .+\.(glsl|frag|vert) %{
    set-option buffer filetype glsl
}

hook global WinSetOption filetype=glsl %{
    require-module glsl
}

hook -group glsl-highlight global WinSetOption filetype=glsl %{
    require-module glsl
    add-highlighter window/glsl ref glsl
    hook -once -always window WinSetOption filetype=.* %{
        remove-highlighter window/glsl
    }
}

provide-module glsl %{

add-highlighter shared/glsl regions
add-highlighter shared/glsl/code default-region group
add-highlighter shared/glsl/string region '"' '"' fill string

add-highlighter shared/glsl/comment_line    region '//' $ fill comment
add-highlighter shared/glsl/comment         region '/\*' '\*/' fill comment

add-highlighter shared/glsl/code/ regex '^\h*(#\h*\w+)' 1:meta
add-highlighter shared/glsl/code/ regex '\b(if|else|switch|case|default|while|do|for|break|continue|return|discard|struct)\b' 0:keyword
add-highlighter shared/glsl/code/ regex '\b(const|in|out|inout|uniform|buffer|shared|attribute|varying|centroid|flat|smooth|noperspective|patch|sample|coherent|volatile|restrict|readonly|writeonly|precise|layout|highp|mediump|lowp|precision)\b' 0:keyword
add-highlighter shared/glsl/code/ regex '\b(void|bool|int|uint|float|double|atomic_uint|bvec[234]|ivec[234]|uvec[234]|vec[234]|dvec[234]|mat[234](x[234])?|dmat[234](x[234])?|[iu]?sampler\w+|[iu]?texture\w+|[iu]?image\w+)\b' 0:type
add-highlighter shared/glsl/code/ regex '\b(true|false)\b' 0:value
add-highlighter shared/glsl/code/ regex '\b(0[xX][0-9a-fA-F]+|[0-9]+(\.[0-9]*)?([eE][+-]?[0-9]+)?)[fFuU]?\b' 0:value
add-highlighter shared/glsl/code/ regex '(==|!=|<=|>=|&&|\|\||\+\+|--|\+=|-=|\*=|/=|%=|<<|>>|[+\-*/%=<>!&|^~?:])' 0:operator

}
