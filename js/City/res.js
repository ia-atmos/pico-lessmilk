// The resources of the game: the window, the colors, the font, the images, the sounds, and the sentences.

var w = 500;
var h = 500;
document.title = "Save the City";

function style(size) {
    return {
        font: size + "px Courier",
        fill: "#fff",
        align: "center"
    };
}

var sentences = [
    "type this sentence to start",
    "great now keep typing",
    "save the city from the bomb",
    "the city is being evacuated right now",
    "so each keystroke is saving lives",
    "oh we have zome kommuncation ichues",
    "can yu styll haer us",
    "ze bomb iz cosyng interrrfrances",
    "kip tyipng ur diong a good zob",
    "yuo svaed allmoost eevrinoe",
    "quysd skjlij qsiap apzokh z",
    "faondzakjazhedluyedanljlcquef lol",
    "- you are not supposed to see this -",
    " - are you a hacker? - "
];

var Load = {
    preload: function() {
        this.stage.backgroundColor = "#e67e22";
        this.load.image("bomb", "images/bomb.png");
        this.load.spritesheet("city", "images/city.png", 400, 48);
        this.load.image("explosion", "images/explosion.png");
        this.load.image("restart", "images/restart.png");
        this.load.audio("fire", "sounds/fire.wav");
        this.load.audio("exp", "sounds/exp.wav");
        this.load.audio("hit", "sounds/hit.wav");
    },
    create: function() {
        this.game.state.start("Play");
    }
};
