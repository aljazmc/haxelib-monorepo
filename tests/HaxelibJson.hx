import haxe.Json;
import sys.FileSystem;
import sys.io.File;

/**
    A universal test, for every library: its haxelib.json names the library
    after its folder, and its classPath and README.md exist.

        haxe -cp tests --run HaxelibJson <library>
**/
class HaxelibJson {
    static function main() {
        var library = Sys.args()[0];
        var json:Dynamic = Json.parse(File.getContent('$library/haxelib.json'));
        check(json.name == library, 'name is ${json.name}, not $library');
        check(FileSystem.isDirectory('$library/${json.classPath}'), 'no classPath ${json.classPath}');
        check(FileSystem.exists('$library/README.md'), "no README.md");
        Sys.println("  HaxelibJson: ok");
    }

    static function check(condition:Bool, message:String) {
        if (!condition) {
            Sys.stderr().writeString('HaxelibJson: $message\n');
            Sys.exit(1);
        }
    }
}
