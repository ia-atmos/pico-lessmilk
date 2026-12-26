var w = 600;
var h = 200;
document.title = "Box Jump";

function style(size) {
    return {
        font: size + "px Arial",
        fill: "#fff"
    };
}

var Load = {
    preload: function() {
        this.stage.backgroundColor = "#9b59b6";
        this.load.image("player", "images/player.png");
        this.load.image("line", "images/line.png");
        this.load.image("cube", "images/cube.png");
        this.load.image("pixel", "images/pixel.png");
        this.load.audio("hit", "sounds/hit.wav");
        this.load.audio("jump", "sounds/jump.wav");
        this.load.audio("music", "sounds/music.wav");
    },
    create: function() {
        this.game.state.start("Play");
    }
};

var ground = h * 2 / 3;
var deaths = 0;

var Play = {
    create: function() {
        this.player = this.add.sprite(60, 0, "player");
        this.player.anchor.setTo(.5, .5);
        this.cubes = this.add.group();
        this.cubes.createMultiple(20, "cube");
        this.cubes.callAll("anchor.setTo", "anchor", 0, 1);
        this.line = this.add.sprite(w / 2, Math.floor(ground), "line");
        this.line.anchor.setTo(.5, .5);
        this.line.body.immovable = true;
        this.hitSound = this.add.audio("hit");
        this.jumpSound = this.add.audio("jump");
        this.deathLabel = this.newLabel(100, h - 35, "0");
        this.levelLabel = this.newLabel(w - 99.5, h - 35, "");
        this.hint = this.newLabel(w / 2 + .5, h - 34.5, "press space to jump");
        this.space = this.input.keyboard.addKey(Phaser.Keyboard.SPACEBAR);
        this.emitter = this.add.emitter(0, 0, 200);
        this.emitter.makeParticles("pixel");
        this.emitter.gravity = 0;
        this.emitter.minParticleSpeed.setTo(-200, -200);
        this.emitter.maxParticleSpeed.setTo(200, 200);
        this.level = 0;
        this.started = false;
        this.newLevel();
    },

    update: function() {
        this.physics.collide(this.player, this.line);
        if (this.player.body.touching.down) this.onGround();
        if (this.player.x >= w - 60) this.nextLevel();
        this.emitter.forEachAlive(function(particle) {
            particle.alpha = this.math.clamp(particle.lifespan / 100, 0, 1);
        }, this);
        this.player.body.gravity.y = 12;
        this.physics.overlap(this.player, this.cubes, this.playerHit, null, this);
    },

    newLabel: function(x, y, text) {
        var label = this.add.text(x, y, text, style(18));
        label.anchor.setTo(.5, .5);
        return label;
    },

    // the player runs after the first jump
    onGround: function() {
        if (this.space.isDown || this.input.activePointer.isDown) {
            this.jump();
            if (!this.started) {
                this.started = true;
                this.add.audio("music").play();
            }
        }
        if (this.started) {
            this.player.alive = true;
            this.player.body.velocity.x = 170;
        }
    },

    jump: function() {
        this.player.body.velocity.y = -250;
        this.jumpSound.play();
        this.rotation = this.add.tween(this.player).to({ angle: this.player.angle + 180 }, 700).start();
    },

    playerHit: function(player) {
        if (!player.alive) return;
        player.alive = false;
        this.emitter.x = player.x + player.width / 2;
        this.emitter.y = player.y + player.height / 2;
        this.emitter.start(true, 300, null, 8);
        this.hitSound.play();
        deaths += 1;
        this.deathLabel.content = deaths;
        this.resetPlayer();
    },

    resetPlayer: function() {
        this.player.x = 60;
        this.player.y = ground - this.player.height / 2 - 30;
        this.player.angle = 0;
        this.player.body.velocity.setTo(0, 0);
        this.player.body.gravity.y = 0;
        if (this.rotation) this.rotation.stop();
    },

    nextLevel: function() {
        this.level += 1;
        this.hint.content = "";
        if (this.level == levels.length) this.game.state.start("Over");
        else this.newLevel();
    },

    // the cubes grow from the ground
    newLevel: function() {
        this.levelLabel.content = (this.level + 1) + "/" + levels.length;
        this.cubes.callAll("kill");
        levels[this.level].forEach(function(k, i) {
            if (k == 0) return;
            var kind = kinds[k];
            var cube = this.cubes.getFirstExists(false);
            cube.reset(100 + i * cube.width, ground - kind.y);
            cube.scale.y = 0;
            this.add.tween(cube.scale).to({ y: kind.height }, 300 * kind.height).start();
        }, this);
        this.resetPlayer();
    }
};

var Over = {
    create: function() {
        var title = this.add.text(w / 2, h / 2 - 20, "you finished the game! :-D", style(30));
        title.anchor.setTo(.5, .5);
        var label = this.add.text(w / 2, h / 2 + 20, "and died " + deaths + " times\ncan you do better?", style(20));
        label.anchor.setTo(.5, .5);
    }
};

var game = new Phaser.Game(w, h, Phaser.AUTO, "game");
game.state.add("Load", Load);
game.state.add("Play", Play);
game.state.add("Over", Over);
game.state.start("Load");
