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

var score = 0;

function rand(n) {
    return Math.floor(Math.random() * n);
}

var Play = {
    create: function() {
        this.cursor = this.input.keyboard.createCursorKeys();
        this.player = this.add.sprite(w / 2, h / 2, "player");
        this.player.body.collideWorldBounds = true;
        this.player.animations.add("down", [0, 1], 10, true);
        this.player.animations.add("right", [2, 3], 10, true);
        this.player.animations.add("up", [4, 5], 10, true);
        this.player.animations.add("left", [6, 7], 10, true);
        this.enemies = [this.newGroup("enemy1"), this.newGroup("enemy2")];
        this.label = this.add.text(15, 10, "score: 0", style(20));
        this.hint = this.add.text(w / 2 + 1, h - 50, "use the arrow keys to move", style(20));
        this.hint.anchor.setTo(.5, 1);
        this.cursor.up.onDown.addOnce(this.hideHint, this);
        this.enemyTime = 0;
        this.scoreTime = 0;
        score = 0;
    },

    update: function() {
        this.move();
        if (this.time.now > this.enemyTime) this.newEnemy();
        if (this.time.now > this.scoreTime) {
            this.scoreTime = this.time.now + 1000;
            score += 1;
            this.label.content = "score: " + score;
        }
        this.enemies.forEach(function(group) {
            this.physics.overlap(this.player, group, this.gameOver, null, this);
        }, this);
    },

    newGroup: function(key) {
        var group = this.add.group();
        group.createMultiple(30, key);
        group.setAll("outOfBoundsKill", true);
        group.callAll("anchor.setTo", "anchor", .5, .5);
        group.callAll("animations.add", "animations", "move");
        return group;
    },

    hideHint: function() {
        this.add.tween(this.hint).to({ alpha: 0 }, 800).start();
    },

    move: function() {
        this.player.body.velocity.setTo(0, 0);
        if (this.cursor.left.isDown) {
            this.player.body.velocity.x = -300;
            this.player.animations.play("left");
        } else if (this.cursor.right.isDown) {
            this.player.body.velocity.x = 300;
            this.player.animations.play("right");
        } else if (this.cursor.up.isDown) {
            this.player.body.velocity.y = -300;
            this.player.animations.play("up");
        } else if (this.cursor.down.isDown) {
            this.player.body.velocity.y = 300;
            this.player.animations.play("down");
        } else {
            this.player.animations.stop();
        }
    },

    // an enemy crosses the screen, from a random side
    newEnemy: function() {
        this.enemyTime = this.time.now + 500;
        var enemy = this.enemies[rand(2)].getFirstExists(false);
        var dx = enemy.width / 2 - 2;
        var dy = enemy.height / 2 - 2;
        var side = rand(4);
        var a = rand(w);
        var b = rand(w);
        var path = [
            { x: a, y: -dy, tox: b, toy: h + enemy.height },
            { x: a, y: h + dy, tox: b, toy: -enemy.height },
            { x: -dx, y: a, tox: w + enemy.width, toy: b },
            { x: w + dx, y: a, tox: -enemy.width, toy: b }
        ][side];
        enemy.reset(path.x, path.y);
        enemy.angle = 90 + Math.atan2(path.y - path.toy, path.x - path.tox) * 180 / Math.PI;
        enemy.animations.play("move", 5, true);
        this.add.tween(enemy).to({ x: path.tox, y: path.toy }, 3000).start();
    },

    gameOver: function() {
        this.game.state.start("Over");
    }
};

var Over = {
    create: function() {
        var label = this.add.text(w / 2, h / 2, "game over\n\nscore: " + score + "\n\npress the UP arrow key\nto restart", style(30));
        label.anchor.setTo(.5, .5);
        this.cursor = this.input.keyboard.createCursorKeys();
        this.readyTime = this.time.now + 800;
        this.add.audio("hit").play();
    },

    update: function() {
        if (this.time.now > this.readyTime && this.cursor.up.isDown) this.game.state.start("Play");
    }
};

var game = new Phaser.Game(w, h, Phaser.AUTO, "game");
game.state.add("Load", Load);
game.state.add("Play", Play);
game.state.add("Over", Over);
game.state.start("Load");
