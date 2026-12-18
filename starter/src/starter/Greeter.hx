package starter;

/**
    The starter library, and the template for new libraries: a greeting for
    someone, or for the world when nobody is named.

    ```haxe
    trace(starter.Greeter.greet("Ada")); // Hello, Ada!
    ```
**/
class Greeter {
    public static inline var WORLD = "world";

    public static function greet(?name:String):String {
        var who = name == null ? "" : StringTools.trim(name);
        return 'Hello, ${who == "" ? WORLD : who}!';
    }
}
