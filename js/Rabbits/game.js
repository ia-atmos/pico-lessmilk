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

var score = 0;
var best = 0;

function rand(n) {
    return Math.floor(Math.random() * n);
}

// the position at an angle and a distance of the center
function orbit(angle, dist) {
    return {
        x: w / 2 + dist * Math.cos(angle - Math.PI / 2),
        y: h / 2 + dist * Math.sin(angle - Math.PI / 2)
    };
}

function newLabel(state, x, y, size, text) {
    var label = state.add.text(x, y, text, style(size));
    label.anchor.setTo(.5, .5);
    return label;
}

function newCircle(state) {
    var circle = state.add.sprite(w / 2, h / 2, "circle");
    circle.anchor.setTo(.5, .5);
    return circle;
}

function newBad(state, y) {
    var bad = state.add.sprite(w / 2, y, "bad");
    bad.anchor.setTo(.5, 1);
    bad.animations.add("walk", [0, 1], 5, true).play();
    return bad;
}

// the space key or a click
function onPress(state, f) {
    state.input.keyboard.addKey(Phaser.Keyboard.SPACEBAR).onDown.add(f, state);
    state.input.onDown.add(f, state);
}

var Menu = {
    create: function() {
        newBad(this, h / 2 - 120);
        newCircle(this);
        newLabel(this, w / 2 + .5, 30, 30, "I Hate Rabbits!");
        newLabel(this, w / 2 + .5, h - 30, 20, "try to save the rabbits by pressing space");
        var label = newLabel(this, w / 2 + .5, h / 2 + .5, 20, "press space to\nstart the game");
        this.add.tween(label.scale).to({ x: 1.1, y: 1.1 }, 300).to({ x: 1, y: 1 }, 300).loop().start();
        onPress(this, this.start);
    },

    start: function() {
        this.game.state.start("Play");
    }
};

var Play = {
    create: function() {
        this.rabbits = this.add.group();
        this.rabbits.createMultiple(30, "rabbit");
        this.rabbits.callAll("anchor.setTo", "anchor", .5, 1);
        this.bad = newBad(this, h / 2);
        this.circle = newCircle(this);
        this.radius = this.circle.width / 2;
        this.hint = newLabel(this, w / 2 + .5, 30, 20, "try to save the rabbits by pressing space");
        this.label = newLabel(this, w / 2, h / 2, 80, "");
        this.hitSound = this.add.audio("haho");
        this.jumpSounds = vowels.map(function(key) {
            return this.add.audio(key);
        }, this);
        this.add.audio("music").play();
        this.level = 0;
        this.turned = true;
        score = 65;
        onPress(this, this.jump);
    },

    // each turn of the enemy is a level
    update: function() {
        this.physics.overlap(this.bad, this.rabbits, this.hit, null, this);
        if (Math.abs(this.bad.angle) > 2) {
            this.turned = true;
        } else if (this.turned) {
            this.turned = false;
            this.nextLevel();
        }
        this.bad.angle += 1.2;
        var pos = orbit(this.bad.rotation, this.radius - 4);
        this.bad.reset(pos.x, pos.y);
    },

    nextLevel: function() {
        this.rabbits.forEachAlive(function(rabbit) {
            var fade = this.add.tween(rabbit).to({ alpha: 0 }, 300).start();
            fade.onComplete.add(rabbit.kill, rabbit);
        }, this);
        if (this.level == levels.length) {
            this.game.state.start("Over");
            return;
        }
        if (this.level == 1) this.add.tween(this.hint).to({ alpha: 0 }, 500).start();
        this.label.content = levels.length - this.level;
        levels[this.level].forEach(function(v, i) {
            if (v == 1) this.newRabbit(i);
        }, this);
        this.level += 1;
    },

    newRabbit: function(i) {
        var rabbit = this.rabbits.getFirstDead();
        var angle = i * Math.PI / 10 + Math.PI / 2;
        var out = orbit(angle, this.radius * 2 + 100);
        rabbit.reset(out.x, out.y);
        rabbit.rotation = angle;
        rabbit.alpha = 1;
        rabbit.pos = i;
        rabbit.jumped = false;
        rabbit.enter = this.add.tween(rabbit).to(orbit(angle, this.radius - 2), 300).start();
    },

    // the next rabbit jumps
    jump: function() {
        var next = null;
        this.rabbits.forEachAlive(function(rabbit) {
            if (!rabbit.jumped && (!next || rabbit.pos < next.pos)) next = rabbit;
        }, this);
        if (!next || next.enter.isRunning) return;
        next.jumped = true;
        this.jumpSounds[rand(vowels.length)].play();
        this.add.tween(next)
            .to(orbit(next.rotation, this.radius + 90), 400)
            .to({ x: next.x, y: next.y }, 600)
            .start();
    },

    hit: function(bad, rabbit) {
        rabbit.kill();
        score -= 1;
        this.hitSound.play();
    }
};

var Over = {
    create: function() {
        best = Math.max(best, score);
        newCircle(this);
        newLabel(this, w / 2 + .5, 40, 30, "you saved " + score + " rabbits");
        newLabel(this, w / 2 + .5, 70, 20, "best score: " + best);
        newLabel(this, w / 2 + .5, h / 2 + .5, 20, "press space to\nrestart the game");
        this.add.audio("yeah").play();
        this.world.alpha = 0;
        this.add.tween(this.world).to({ alpha: 1 }, 1000).start();
        this.readyTime = this.time.now + 500;
        onPress(this, this.restart);
    },

    restart: function() {
        if (this.time.now < this.readyTime) return;
        this.world.alpha = 1;
        this.game.state.start("Play");
    }
};

var game = new Phaser.Game(w, h, Phaser.AUTO, "game");
game.state.add("Load", Load);
game.state.add("Menu", Menu);
game.state.add("Play", Play);
game.state.add("Over", Over);
game.state.start("Load");
