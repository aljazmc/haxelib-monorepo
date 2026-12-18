import haxe.Json;
import haxe.io.Path;
import haxe.zip.Entry;
import haxe.zip.Writer;
import sys.FileSystem;
import sys.io.File;

/**
    Checks the haxelib.json of a library and packs the library into
    build/<name>-<version>.zip, the file `haxelib submit` takes, without its
    tests:

        haxe --run Build <library>
**/
class Build {
    static final REQUIRED = [
        "name", "license", "version", "classPath", "releasenote", "contributors"
    ];
    static final LICENSES = ["GPL", "LGPL", "MIT", "BSD", "Public", "Apache"];

    static function main() {
        var args = Sys.args();
        if (args.length != 1) fail("usage: haxe --run Build <library>");
        var library = args[0];
        if (!FileSystem.exists('$library/haxelib.json'))
            fail('library not found: $library');

        var json:Dynamic = Json.parse(File.getContent('$library/haxelib.json'));
        for (field in REQUIRED)
            if (!Reflect.hasField(json, field))
                fail('$library/haxelib.json has no "$field"');
        if (json.name != library)
            fail('$library/haxelib.json is named "${json.name}", not "$library"');
        if (!LICENSES.contains(json.license))
            fail('$library/haxelib.json: license is one of ${LICENSES.join(", ")}');
        if (!~/^\d+\.\d+\.\d+(-(alpha|beta|rc)\.\d+)?$/.match(json.version))
            fail('$library/haxelib.json: version is not major.minor.patch');
        if (!FileSystem.isDirectory(Path.join([library, json.classPath])))
            fail('$library/haxelib.json: classPath ${json.classPath} is missing');

        var entries = new List<Entry>();
        add(library, "", entries);
        FileSystem.createDirectory("build");
        var output = 'build/$library-${json.version}.zip';
        var file = File.write(output);
        new Writer(file).write(entries);
        file.close();
        Sys.println('created: $output');
    }

    /** Adds the files of a folder, all but tests/, to entries. **/
    static function add(root:String, folder:String, entries:List<Entry>) {
        var names = FileSystem.readDirectory(Path.join([root, folder]));
        names.sort(Reflect.compare);
        for (name in names) {
            var path = folder == "" ? name : '$folder/$name';
            if (path == "tests") continue;
            if (FileSystem.isDirectory(Path.join([root, path]))) {
                add(root, path, entries);
                continue;
            }
            var bytes = File.getBytes(Path.join([root, path]));
            var entry:Entry = {
                fileName: path,
                fileSize: bytes.length,
                fileTime: new Date(1980, 0, 1, 0, 0, 0), // the first a zip can hold: packages do not change with the clock
                compressed: false,
                dataSize: bytes.length,
                data: bytes,
                crc32: haxe.crypto.Crc32.make(bytes),
            };
            haxe.zip.Tools.compress(entry, 9);
            entries.add(entry);
        }
    }

    static function fail(message:String) {
        Sys.stderr().writeString(message + "\n");
        Sys.exit(1);
    }
}
