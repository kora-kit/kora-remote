enum RemoteKey {
  powerToggle('power_toggle'),
  powerOn('power_on'),
  powerOff('power_off'),
  volumeUp('volume_up'),
  volumeDown('volume_down'),
  mute('mute'),
  channelUp('channel_up'),
  channelDown('channel_down'),
  up('up'),
  down('down'),
  left('left'),
  right('right'),
  select('select'),
  back('back'),
  home('home'),
  menu('menu'),
  info('info'),
  input('input'),
  play('play'),
  pause('pause'),
  playPause('play_pause'),
  stop('stop'),
  rewind('rewind'),
  fastForward('fast_forward'),
  previous('previous'),
  next('next'),
  digit0('digit_0'),
  digit1('digit_1'),
  digit2('digit_2'),
  digit3('digit_3'),
  digit4('digit_4'),
  digit5('digit_5'),
  digit6('digit_6'),
  digit7('digit_7'),
  digit8('digit_8'),
  digit9('digit_9'),
  red('red'),
  green('green'),
  yellow('yellow'),
  blue('blue'),
  captions('captions');

  new(this.id);

  final String id;

  static RemoteKey? fromId(String id) {
    for (final key in values) {
      if (key.id == id) return key;
    }
    return null;
  }
}
