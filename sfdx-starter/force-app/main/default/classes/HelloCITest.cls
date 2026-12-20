@IsTest
private class HelloCITest {
    @IsTest
    static void greetsByName() {
        System.assert(HelloCI.greet('Vidhya').startsWith('Hello'), 'Greeting should start with Hello');
    }
}
