import starter.Greeter;
import utest.Assert;
import utest.Runner;
import utest.ui.Report;

class TestMain extends utest.Test {
    static function main() {
        var runner = new Runner();
        runner.addCase(new TestMain());
        Report.create(runner);
        runner.run();
    }

    function testName() {
        Assert.equals("Hello, Ada!", Greeter.greet("Ada"));
    }

    function testTrimmed() {
        Assert.equals("Hello, Ada!", Greeter.greet("  Ada "));
    }

    function testNobody() {
        Assert.equals("Hello, world!", Greeter.greet());
        Assert.equals("Hello, world!", Greeter.greet(" "));
    }
}
