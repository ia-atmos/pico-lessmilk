// The resources of the game: the window, the colors, the font, the images, and the sound.

var w = 350;
var h = 350;
document.title = "Run";

function style(size) {
    return {
        font: size + "px Arial",
        fill: "#fff",
        align: "center"
    };
}

var Load = {
    preload: function() {
        this.stage.backgroundColor = "#34495e";
        this.load.spritesheet("player", "images/player.png", 20, 24);
        this.load.spritesheet("enemy1", "images/enemy1.png", 32, 36);
        this.load.spritesheet("enemy2", "images/enemy2.png", 28, 40);
        this.load.audio("hit", "sounds/hit.wav");
    },
    create: function() {
        this.game.state.start("Play");
    }
};
