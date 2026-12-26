export class AlarmSound {
    constructor() {
        this._context = null;
        this._nodes = [];
        this.playing = false;
    }

    start() {
        if (this.playing || typeof window === 'undefined') return;
        const AudioContextClass = window.AudioContext || window.webkitAudioContext;
        if (!AudioContextClass) return;
        try {
            const context = new AudioContextClass();
            const tone = context.createOscillator();
            const volume = context.createGain();
            const tremolo = context.createOscillator();
            const tremoloDepth = context.createGain();

            tone.type = 'sine';
            tone.frequency.value = 880;
            volume.gain.value = 0.06;
            tremolo.frequency.value = 2;
            tremoloDepth.gain.value = 0.04;

            tremolo.connect(tremoloDepth);
            tremoloDepth.connect(volume.gain);
            tone.connect(volume);
            volume.connect(context.destination);
            tremolo.start();
            tone.start();

            this._context = context;
            this._nodes = [tone, tremolo];
            this.playing = true;
        } catch (error) {
            this.stop();
        }
    }

    stop() {
        for (const node of this._nodes) {
            try { node.stop(); } catch (error) {}
        }
        this._nodes = [];
        if (this._context) {
            try { this._context.close(); } catch (error) {}
            this._context = null;
        }
        this.playing = false;
    }
}
