import 'dart:async';

import 'package:brick_remote/features/controls/domain/outside_control.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

const _title = 'title';
const _keys = 'keys';
const _status = 'status';
const _widget = 'RemoteControlWidget';
const _group = 'group.dev.brick.brickRemote';

class HomeWidgetSurface implements ControlSurface {
  const new();

  static Future<void> prepare() async {
    try {
      await HomeWidget.setAppGroupId(_group);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  static Future<void> listen(FutureOr<void> Function(Uri?) onPress) async {
    await prepare();
    try {
      await HomeWidget.registerInteractivityCallback(onPress);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  @override
  Future<void> show(ControlView view) async {
    try {
      await HomeWidget.saveWidgetData<String>(_title, view.title);
      await HomeWidget.saveWidgetData<String>(
        _keys,
        [for (final key in view.keys) key.id].join(','),
      );
      await HomeWidget.saveWidgetData<String>(_status, view.status ?? '');
      await HomeWidget.updateWidget(androidName: _widget, iOSName: _widget);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  @override
  Future<ControlView?> current() async {
    try {
      final title = await HomeWidget.getWidgetData<String>(_title);
      if (title == null) return null;
      final keys = await HomeWidget.getWidgetData<String>(_keys) ?? '';
      return ControlView(
        title: title,
        keys: {for (final id in keys.split(',')) ?RemoteKey.fromId(id)},
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
