var w = 300;
var h = 500;
document.title = "Pixel War";

function style(size) {
    return {
        font: size + "px Arial",
        fill: "#fff",
        align: "center"
    };
}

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

var score = 0;

function rand(n) {
    return Math.floor(Math.random() * n);
}

// where the shots leave the ship, for each evolution
var shots = [
    [.5],
    [.25, .75],
    [0, .5, 1]
];

var Intro = {
    create: function() {
        this.add.sprite(0, 0, "bg");
        this.cursor = this.input.keyboard.createCursorKeys();
    },

    update: function() {
        if (this.cursor.up.isDown) this.game.state.start("Play");
    }
};

var Play = {
    create: function() {
        this.cursor = this.input.keyboard.createCursorKeys();
        this.enemies = this.newGroup(25, "enemy");
        this.fires = this.newGroup(25, "fire");
        this.bonuses = this.newGroup(3, "bonus");
        this.bonuses.callAll("anchor.setTo", "anchor", .5, .5);
        this.bullets = this.newGroup(25, "bullet");
        this.bullets.callAll("animations.add", "animations", "move");
        this.playerY = h - 70;
        this.player = this.add.sprite(w / 2, this.playerY, "player");
        this.player.body.collideWorldBounds = true;
        this.hitSound = this.add.audio("hit");
        this.fireSound = this.add.audio("fire");
        this.expSound = this.add.audio("exp");
        this.bonusSound = this.add.audio("bonus");
        this.emitter = this.add.emitter(0, 0, 200);
        this.emitter.makeParticles("pixel");
        this.emitter.gravity = 0;
        this.fireTime = 0;
        this.bonusTime = 0;
        this.enemyTime = 0;
        this.bulletTime = 0;
        this.lives = 3;
        this.evolution = 0;
        score = 0;
        this.livesLabel = this.add.text(w - 25, 10, this.lives, style(30));
        this.scoreLabel = this.add.text(10, 10, "0", style(30));
    },

    update: function() {
        this.player.body.velocity.x = 0;
        if (this.cursor.left.isDown) this.player.body.velocity.x = -350;
        else if (this.cursor.right.isDown) this.player.body.velocity.x = 350;
        if (this.cursor.up.isDown && this.time.now > this.fireTime) this.fire();
        if (this.time.now > this.enemyTime) this.newEnemy();
        if (this.time.now > this.bulletTime) this.newBullet();
        if (this.time.now > this.bonusTime) this.newBonus();
        this.physics.overlap(this.player, this.enemies, this.playerHit, null, this);
        this.physics.overlap(this.fires, this.enemies, this.enemyHit, null, this);
        this.physics.overlap(this.player, this.bonuses, this.takeBonus, null, this);
        this.physics.overlap(this.player, this.bullets, this.playerHit, null, this);
    },

    newGroup: function(n, key) {
        var group = this.add.group();
        group.createMultiple(n, key);
        group.setAll("outOfBoundsKill", true);
        return group;
    },

    newEnemy: function() {
        this.enemyTime = this.time.now + 250;
        var enemy = this.enemies.getFirstExists(false);
        if (!enemy) return;
        enemy.body.setSize(enemy.width, enemy.height / 2, 0, 0);
        enemy.reset(rand(w / enemy.width - 1) * enemy.width + 7, -enemy.height);
        enemy.body.velocity.y = 300;
    },

    // faster as the score grows
    newBullet: function() {
        this.bulletTime = this.time.now + 1000 - score / 2;
        var bullet = this.bullets.getFirstExists(false);
        if (!bullet) return;
        bullet.reset(rand(w - bullet.width), -bullet.height);
        bullet.body.velocity.y = 350;
        bullet.animations.play("move", 4, true);
    },

    newBonus: function() {
        this.bonusTime = this.time.now + 5000;
        var bonus = this.bonuses.getFirstExists(false);
        bonus.reset(rand(w - bonus.width) + bonus.width / 2, -bonus.height / 2);
        bonus.body.velocity.y = 150;
        this.add.tween(bonus).to({ angle: 360 }, 3500).start();
    },

    fire: function() {
        this.fireTime = this.time.now + 300;
        this.fireSound.play();
        shots[this.evolution].forEach(function(dx) {
            var fire = this.fires.getFirstExists(false);
            fire.reset(this.player.x + this.player.width * dx - fire.width / 2, this.player.y - fire.height);
            fire.body.velocity.y = -500;
        }, this);
        this.kick(5, 50);
    },

    kick: function(dy, time) {
        this.add.tween(this.player).to({ y: this.playerY + dy }, time).to({ y: this.playerY }, time).start();
    },

    playerHit: function(player, enemy) {
        enemy.kill();
        this.hitSound.play();
        this.kick(20, 100);
        this.evolution = 0;
        this.lives -= 1;
        this.livesLabel.content = this.lives;
        if (this.lives == 0) this.game.state.start("Over");
    },

    takeBonus: function(player, bonus) {
        bonus.kill();
        this.bonusSound.play();
        this.evolution = Math.min(this.evolution + 1, shots.length - 1);
        this.addScore(100);
    },

    enemyHit: function(fire, enemy) {
        fire.kill();
        enemy.kill();
        this.expSound.play();
        this.emitter.x = enemy.x + enemy.width / 2;
        this.emitter.y = enemy.y + enemy.height / 2;
        this.emitter.start(true, 300, null, 10);
        this.addScore(10);
    },

    addScore: function(n) {
        score += n;
        this.scoreLabel.content = score;
    }
};

var Over = {
    create: function() {
        var label = this.add.text(w / 2, h / 2, "game over\n\nscore: " + score + "\n\npress the UP arrow\nkey to restart", style(30));
        label.anchor.setTo(.5, .5);
        this.cursor = this.input.keyboard.createCursorKeys();
        this.readyTime = this.time.now + 800;
        this.add.audio("dead").play();
    },

    update: function() {
        if (this.time.now > this.readyTime && this.cursor.up.isDown) this.game.state.start("Play");
    }
};

var game = new Phaser.Game(w, h, Phaser.AUTO, "game");
game.state.add("Load", Load);
game.state.add("Intro", Intro);
game.state.add("Play", Play);
game.state.add("Over", Over);
game.state.start("Load");
