// The resources of the game: the window, the colors, the font, the images, the sounds, and the levels.

var w = 450;
var h = 450;
document.title = "I Hate Rabbits";

function style(size) {
    return {
        font: size + "px Arial",
        fill: "#fff",
        align: "center"
    };
}

// the rabbits of each level, around the circle
var levels = [
    [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0],
    [0, 0, 0, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0],
    [0, 0, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 0],
    [1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1],
    [0, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 1],
    [0, 0, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1],
    [0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1],
    [0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0],
    [0, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
];

// the sounds of the jumps
var vowels = ["a", "e", "i", "o", "u"];

var Load = {
    preload: function() {
        this.stage.backgroundColor = "#2ecc71";
        this.load.image("rabbit", "images/rabbit2.png");
        this.load.image("circle", "images/circle.png");
        this.load.spritesheet("bad", "images/bad.png", 36, 40);
        this.load.audio("music", "sounds/music.wav");
        this.load.audio("a", "sounds/a.mp3");
        this.load.audio("e", "sounds/e.mp3");
        this.load.audio("i", "sounds/i.mp3");
        this.load.audio("o", "sounds/o.mp3");
        this.load.audio("u", "sounds/u.mp3");
        this.load.audio("yeah", "sounds/yeah.mp3");
        this.load.audio("haho", "sounds/haho.mp3");
    },
    create: function() {
        this.game.state.start("Menu");
    }
};
