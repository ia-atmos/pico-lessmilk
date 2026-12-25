// The resources of the game: the window, the color, the images, and the sound.

var w = 350;
var h = 350;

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
