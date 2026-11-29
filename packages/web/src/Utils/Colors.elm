module Utils.Colors exposing (Color, colors)

import Css


type alias Color =
    Css.ColorValue Css.NonMixable



-- The palette lives in styles.css so that it can follow `prefers-color-scheme`.


cssVariable : String -> Color
cssVariable name =
    let
        base : Color
        base =
            Css.transparent
    in
    { base | value = "var(--color-" ++ name ++ ")" }


colors :
    { link : Color
    , linkVisited : Color
    , border : Color
    , card : Color
    , text : Color
    , text2 : Color
    }
colors =
    { link = cssVariable "link"
    , linkVisited = cssVariable "link-visited"
    , border = cssVariable "border"
    , card = cssVariable "card"
    , text = cssVariable "text"
    , text2 = cssVariable "text2"
    }
