package com.samsi.musicplayer

import com.ryanheise.audioservice.AudioServiceActivity

// AudioServiceActivity menjaga engine Flutter tetap hidup saat musik diputar
// di latar belakang (notifikasi & kontrol layar kunci).
class MainActivity : AudioServiceActivity()
