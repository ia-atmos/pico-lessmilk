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

var Play = {
    create: function() {
        this.city = this.add.sprite(w / 2, h - 55, "city");
        this.city.anchor.setTo(.5, 1);
        this.bomb = this.add.sprite(w / 2, -40, "bomb");
        this.bomb.anchor.setTo(.5, .5);
        this.letters = this.add.group();
        this.fireSound = this.add.audio("fire");
        this.expSound = this.add.audio("exp");
        this.hitSound = this.add.audio("hit");
        this.hint = this.add.text(w / 2, h / 2 - 80, "use your keyboad\nto type the sentence below", style(25));
        this.hint.anchor.setTo(.5, .5);
        this.level = 0;
        this.score = 0;
        this.held = false;
        this.dead = false;
        this.newSentence();
    },

    update: function() {
        if (this.dead) return;
        this.type();
        this.letters.forEachAlive(function(letter) {
            if (letter.y + 20 < 0) {
                this.remove(letter);
            } else if (letter.y + 20 < this.bomb.bottomLeft.y) {
                this.remove(letter);
                this.hitSound.play();
                this.add.tween(this.bomb).to({ y: "-20" }, 50).start();
            }
        }, this);
        if (this.bomb.y > h - 115) this.explode();
    },

    // a text has no `kill`
    remove: function(letter) {
        letter.alive = false;
        letter.visible = false;
    },

    // the letters appear one after the other
    newSentence: function() {
        this.sentence = sentences[this.level];
        this.texts = [];
        this.i = 0;
        for (var i = 0; i < this.sentence.length; i++) {
            if (this.sentence[i] != " ") {
                var x = (w - this.sentence.length * 13) / 2 + i * 13;
                var text = this.add.text(x, h - 40, this.sentence[i], style(20));
                text.alpha = 0;
                this.add.tween(text).delay(i * 20).to({ alpha: 1 }, 200).start();
                this.letters.add(text);
                this.texts[i] = text;
            }
        }
        this.level += 1;
        if (this.level == 2) this.bomb.body.velocity.y = 90;
    },

    // a key that is held counts only once
    type: function() {
        if (this.sentence[this.i] == " ") this.i += 1;
        var key = this.sentence.charCodeAt(this.i) - 32;
        if (!this.input.keyboard.isDown(key)) {
            this.held = false;
        } else if (!this.held) {
            this.held = true;
            this.fire(this.texts[this.i]);
            this.i += 1;
            if (this.i == this.sentence.length) this.newSentence();
        }
    },

    fire: function(text) {
        if (this.score == 0) this.add.tween(this.hint).to({ alpha: 0 }, 500).start();
        this.score += 5;
        this.fireSound.play();
        this.add.tween(text).to({
            x: w / 2,
            y: this.bomb.y - 20
        }, (h - this.bomb.y) * 3).start();
    },

    // the explosion grows, while it and the city shake
    explode: function() {
        this.dead = true;
        this.expSound.play();
        this.bomb.kill();
        this.letters.forEachAlive(this.remove, this);
        var explosion = this.add.sprite(w / 2, h - 55, "explosion");
        explosion.anchor.setTo(.5, 1);
        explosion.scale.setTo(.3, .3);
        var grow = this.add.tween(explosion.scale).to({ x: 1, y: 1 }, 500).start();
        grow.onComplete.add(this.showScore, this);
        this.add.tween(explosion).delay(1500).to({ alpha: 0 }, 2000).start();
        var group = this.add.group();
        group.add(explosion);
        group.add(this.city);
        var shake = this.add.tween(group);
        [15, 15, 7.5].forEach(function(y) {
            shake.to({ y: "-" + y }, 50).to({ y: "+" + y * 2 }, 100).to({ y: "-" + y }, 50);
        });
        shake.start();
    },

    showScore: function() {
        this.city.frame = 1;
        var text = this.add.text(w / 2, 100, "the city is gone. you saved " + this.score + " lives", style(18));
        text.anchor.setTo(.5, 0);
        text.alpha = 0;
        this.add.tween(text).delay(1000).to({ alpha: 1 }, 1000).start();
        var restart = this.add.button(w / 2, 200, "restart", this.restart, this);
        restart.anchor.setTo(.5, .5);
        restart.alpha = 0;
        this.add.tween(restart).delay(2000).to({ alpha: 1 }, 1000).start();
    },

    restart: function() {
        this.game.state.start("Play");
    }
};

var game = new Phaser.Game(w, h, Phaser.AUTO, "game");
game.state.add("Load", Load);
game.state.add("Play", Play);
game.state.start("Load");
