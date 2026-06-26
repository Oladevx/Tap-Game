import 'dart:js' as js;

class AudioSynth {
  static bool _injected = false;
  static bool isMuted = false;

  static void init() {
    if (_injected) return;
    try {
      js.context.callMethod('eval', ["""
        let menuMusic = null;
        let gameMusic = null;
        let gameMusicChannel = -1;
        window.isMuted = false;

        window.setMuted = function(muted) {
          window.isMuted = muted;
          try {
            if (menuMusic) {
              menuMusic.volume = muted ? 0.0 : 0.4;
            }
            if (gameMusic) {
              gameMusic.volume = muted ? 0.0 : 0.45;
            }
          } catch(e) {}
        };

        window.playMenuMusic = function() {
          try {
            if (gameMusic) { gameMusic.pause(); gameMusic.currentTime = 0; gameMusicChannel = -1; }
            if (!menuMusic) {
              menuMusic = new Audio('assets/audio/menu_music.wav');
              menuMusic.loop = true;
            }
            menuMusic.volume = window.isMuted ? 0.0 : 0.4;
            menuMusic.play().catch(function(e) { console.log('Menu music blocked:', e); });
          } catch(e) {}
        };

        window.playGameplayMusic = function(channel) {
          try {
            if (menuMusic) { menuMusic.pause(); menuMusic.currentTime = 0; }
            channel = channel || 0;
            let track = 'assets/audio/game_music.wav';
            if (channel === 1) track = 'assets/audio/fuji_music.wav';
            if (channel === 2) track = 'assets/audio/chill_music.wav';
            
            if (gameMusicChannel !== channel) {
              if (gameMusic) { gameMusic.pause(); }
              gameMusic = new Audio(track);
              gameMusic.loop = true;
              gameMusicChannel = channel;
            }
            gameMusic.volume = window.isMuted ? 0.0 : 0.45;
            gameMusic.play().catch(function(e) { console.log('Game music blocked:', e); });
          } catch(e) {}
        };

        window.stopMusic = function() {
          try {
            if (menuMusic) { menuMusic.pause(); menuMusic.currentTime = 0; }
            if (gameMusic) { gameMusic.pause(); gameMusic.currentTime = 0; gameMusicChannel = -1; }
          } catch(e) {}
        };

        window.synthPlayJump = function() {
          if (window.isMuted) return;
          try {
            let ctx = new (window.AudioContext || window.webkitAudioContext)();
            let osc = ctx.createOscillator();
            let gain = ctx.createGain();
            osc.connect(gain);
            gain.connect(ctx.destination);
            
            osc.type = 'triangle';
            osc.frequency.setValueAtTime(150, ctx.currentTime);
            osc.frequency.exponentialRampToValueAtTime(600, ctx.currentTime + 0.15);
            
            gain.gain.setValueAtTime(0.15, ctx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.15);
            
            osc.start();
            osc.stop(ctx.currentTime + 0.15);
          } catch(e) {}
        };

        window.synthPlayDoubleJump = function() {
          if (window.isMuted) return;
          try {
            let ctx = new (window.AudioContext || window.webkitAudioContext)();
            let osc = ctx.createOscillator();
            let gain = ctx.createGain();
            osc.connect(gain);
            gain.connect(ctx.destination);
            
            osc.type = 'sine';
            osc.frequency.setValueAtTime(250, ctx.currentTime);
            osc.frequency.exponentialRampToValueAtTime(800, ctx.currentTime + 0.2);
            
            gain.gain.setValueAtTime(0.15, ctx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.2);
            
            osc.start();
            osc.stop(ctx.currentTime + 0.2);
          } catch(e) {}
        };

        window.synthPlayLand = function() {
          if (window.isMuted) return;
          try {
            let ctx = new (window.AudioContext || window.webkitAudioContext)();
            let osc = ctx.createOscillator();
            let gain = ctx.createGain();
            osc.connect(gain);
            gain.connect(ctx.destination);
            
            osc.type = 'triangle';
            osc.frequency.setValueAtTime(90, ctx.currentTime);
            osc.frequency.exponentialRampToValueAtTime(40, ctx.currentTime + 0.08);
            
            gain.gain.setValueAtTime(0.2, ctx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.08);
            
            osc.start();
            osc.stop(ctx.currentTime + 0.08);
          } catch(e) {}
        };

        window.synthPlayCrash = function() {
          if (window.isMuted) return;
          try {
            let ctx = new (window.AudioContext || window.webkitAudioContext)();
            let bufferSize = ctx.sampleRate * 0.4;
            let buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
            let data = buffer.getChannelData(0);
            for (let i = 0; i < bufferSize; i++) {
              data[i] = Math.random() * 2 - 1;
            }
            
            let noise = ctx.createBufferSource();
            noise.buffer = buffer;
            
            let filter = ctx.createBiquadFilter();
            filter.type = 'lowpass';
            filter.frequency.setValueAtTime(1000, ctx.currentTime);
            filter.frequency.exponentialRampToValueAtTime(100, ctx.currentTime + 0.4);
            
            let gain = ctx.createGain();
            gain.gain.setValueAtTime(0.3, ctx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.4);
            
            noise.connect(filter);
            filter.connect(gain);
            gain.connect(ctx.destination);
            
            noise.start();
            noise.stop(ctx.currentTime + 0.4);
          } catch(e) {}
        };

        window.synthPlayMilestone = function() {
          if (window.isMuted) return;
          try {
            let ctx = new (window.AudioContext || window.webkitAudioContext)();
            let notes = [261.63, 329.63, 392.00, 523.25];
            notes.forEach((freq, idx) => {
              let osc = ctx.createOscillator();
              let gain = ctx.createGain();
              osc.connect(gain);
              gain.connect(ctx.destination);
              
              osc.type = 'sine';
              osc.frequency.setValueAtTime(freq, ctx.currentTime + idx * 0.08);
              
              gain.gain.setValueAtTime(0.12, ctx.currentTime + idx * 0.08);
              gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + idx * 0.08 + 0.25);
              
              osc.start(ctx.currentTime + idx * 0.08);
              osc.stop(ctx.currentTime + idx * 0.08 + 0.25);
            });
          } catch(e) {}
        };

        window.synthPlayCoin = function() {
          if (window.isMuted) return;
          try {
            let ctx = new (window.AudioContext || window.webkitAudioContext)();
            let osc = ctx.createOscillator();
            let gain = ctx.createGain();
            osc.connect(gain);
            gain.connect(ctx.destination);
            
            osc.type = 'sine';
            osc.frequency.setValueAtTime(987.77, ctx.currentTime); // B5
            osc.frequency.setValueAtTime(1318.51, ctx.currentTime + 0.08); // E6
            
            gain.gain.setValueAtTime(0.12, ctx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.25);
            
            osc.start();
            osc.stop(ctx.currentTime + 0.25);
          } catch(e) {}
        };

        window.synthSpeak = function(text) {
          if (window.isMuted) return;
          try {
            let key = '';
            let lower = text.toLowerCase();
            // Match most specific phrases first
            if (lower.includes('wole') || lower.includes('sharpaly') || lower.includes('change dey')) {
              key = 'welcome';
            } else if (lower.includes('waste my time') || lower.includes('wan try again') || lower.includes('enter enter')) {
              key = 'try_again';
            } else if (lower.includes('jam') || lower.includes('chineke') || lower.includes('comot') || lower.includes('scatter')) {
              key = Math.random() > 0.5 ? 'crash' : 'game_over_female';
            } else if (lower.includes('oga driver') || lower.includes('dey try')) {
              key = 'milestone_500';
            } else if (lower.includes('e don do') || lower.includes('you too much') || lower.includes('keep am going')) {
              key = 'milestone_250';
            } else if (lower.includes('legend') || lower.includes('no shaking')) {
              key = 'milestone_1000';
            } else if (lower.includes('fresh') || lower.includes('na levels') || lower.includes('moto don')) {
              key = 'upgrade';
            } else if (lower.includes('ibadan') || lower.includes('oyo state')) {
              key = 'city_ibadan';
            } else if (lower.includes('benin') || lower.includes('drop your load')) {
              key = 'city_benin';
            } else if (lower.includes('enugu') || lower.includes('coal city')) {
              key = 'city_enugu';
            } else if (lower.includes('calabar') || lower.includes('clean city')) {
              key = 'city_calabar';
            } else if (lower.includes('ph city') || lower.includes('shine your eye') || lower.includes('port harcourt')) {
              key = 'city_ph';
            } else if (lower.includes('lokoja') || lower.includes('confluence')) {
              key = 'city_lokoja';
            } else if (lower.includes('abuja') || lower.includes('capital city')) {
              key = 'city_abuja';
            } else if (lower.includes('kaduna') || lower.includes('crocodile')) {
              key = 'city_kaduna';
            } else if (lower.includes('kano') || lower.includes('sannu da zuwa')) {
              key = 'city_kano';
            } else if (lower.includes('zaria')) {
              key = 'city_zaria';
            } else if (lower.includes('katsina')) {
              key = 'city_katsina';
            } else if (lower.includes('sokoto')) {
              key = 'city_sokoto';
            } else if (lower.includes('cotonou')) {
              key = 'city_cotonou';
            } else if (lower.includes('accra')) {
              key = 'city_accra';
            } else if (lower.includes('london') || lower.includes('mind the gap')) {
              key = 'city_london';
            } else if (lower.includes('mars') || lower.includes('rocket don land')) {
              key = 'city_mars';
            } else if (lower.includes('drop money') || lower.includes('agbero') || lower.includes('oya drop')) {
              key = 'agbero';
            } else if (lower.includes('wait small') || lower.includes('check change') || lower.includes('park make')) {
              key = 'pause';
            } else if (lower.includes('boost') || lower.includes('jet speed') || lower.includes('looking back')) {
              key = 'turbo_start';
            }
            
            if (key) {
              let audio = new Audio('assets/audio/' + key + '.mp3');
              audio.volume = 1.0;
              audio.play().catch(function(e) { console.log('Audio play blocked:', e); });
            }
          } catch(e) {
            console.error("Error playing voice:", e);
          }
        };
      """]);
      _injected = true;
    } catch (e) {
      // Safe guard
    }
  }

  static void setMuted(bool mute) {
    isMuted = mute;
    init();
    try {
      js.context.callMethod('setMuted', [mute]);
    } catch (e) {}
  }

  static void playJump() {
    init();
    try {
      js.context.callMethod('synthPlayJump');
    } catch (e) {}
  }

  static void playDoubleJump() {
    init();
    try {
      js.context.callMethod('synthPlayDoubleJump');
    } catch (e) {}
  }

  static void playLand() {
    init();
    try {
      js.context.callMethod('synthPlayLand');
    } catch (e) {}
  }

  static void playCrash() {
    init();
    try {
      js.context.callMethod('synthPlayCrash');
    } catch (e) {}
  }

  static void playMilestone() {
    init();
    try {
      js.context.callMethod('synthPlayMilestone');
    } catch (e) {}
  }

  static void playCoin() {
    init();
    try {
      js.context.callMethod('synthPlayCoin');
    } catch (e) {}
  }

  static void speak(String text) {
    init();
    try {
      js.context.callMethod('synthSpeak', [text]);
    } catch (e) {}
  }

  static void playMenuMusic() {
    init();
    try {
      js.context.callMethod('playMenuMusic');
    } catch (e) {}
  }

  static void playGameplayMusic([int channel = 0]) {
    init();
    try {
      js.context.callMethod('playGameplayMusic', [channel]);
    } catch (e) {}
  }

  static void stopMusic() {
    init();
    try {
      js.context.callMethod('stopMusic');
    } catch (e) {}
  }
}
