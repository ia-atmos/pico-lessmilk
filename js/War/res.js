// The resources of the game: the window, the color, the images, and the sounds.

var w = 300;
var h = 500;

var Load = {
    preload: function() {
        this.stage.backgroundColor = "#2980b9";
        this.load.image("bg", "images/bg.png");
        this.load.image("player", "images/player.png");
        this.load.image("fire", "images/fire.png");
        this.load.image("bonus", "images/bonus.png");
        this.load.image("pixel", "images/pixel.png");
        this.load.spritesheet("bullet", "images/bullet.png", 16, 32);
        this.load.image("enemy", "images/enemy.png");
        this.load.audio("hit", "sounds/hit.wav");
        this.load.audio("fire", "sounds/fire.wav");
        this.load.audio("exp", "sounds/exp.wav");
        this.load.audio("dead", "sounds/dead.wav");
        this.load.audio("bonus", "sounds/bonus.wav");
    },
    create: function() {
        this.game.state.start("Intro");
    }
};
