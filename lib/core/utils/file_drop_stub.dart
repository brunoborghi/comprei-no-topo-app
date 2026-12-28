import 'package:comprei_no_topo_app/core/utils/file_drop.dart';
import 'package:flutter/foundation.dart';

const bool canDropFiles = false;

/// Fora do navegador não há arraste.
VoidCallback listenFileDrop({
  required DropArea contains,
  required ValueChanged<bool> onHover,
  required ValueChanged<DroppedFile> onDrop,
}) => () {};
