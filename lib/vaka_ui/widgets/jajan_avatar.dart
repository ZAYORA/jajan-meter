import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../jajan_theme.dart';

/// Avatar bawaan berupa ilustrasi wajah orang (SVG, gambar orisinal). Hanya
/// [id] yang disimpan di akun, jadi gambar bisa diganti tanpa mengubah data.
class AvatarPilihan {
  const AvatarPilihan({
    required this.id,
    required this.label,
    required this.svg,
  });

  final String id;
  final String label;
  final String svg;
}

const daftarAvatar = <AvatarPilihan>[
  AvatarPilihan(
    id: 'sanggul',
    label: 'Sanggul',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#FDE7C8"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#F4A261"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#D9A57F"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#D9A57F" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#D9A57F"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#D9A57F"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#EBC09A"/><circle cx="58" cy="124" r="4.5" fill="#F2C14E"/><circle cx="142" cy="124" r="4.5" fill="#F2C14E"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#4A2E22" stroke-width="3.4" stroke-linecap="round"/><path d="M74 93 Q82 89 90 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#4A2E22" stroke-width="3.4" stroke-linecap="round"/><path d="M110 93 Q118 89 126 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#D9A57F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M85 124 Q100 142 115 124 Z" fill="#7A2E2E"/><path d="M87 124 Q100 130 113 124 L113 125.5 Q100 131.5 87 125.5 Z" fill="#FFFFFF"/><path d="M57 104 C52 60 76 46 100 46 C124 46 148 60 143 104 C138 86 126 74 100 74 C74 74 62 86 57 104 Z" fill="#4A2E22"/><circle cx="100" cy="38" r="17" fill="#4A2E22"/><path d="M86 40 Q100 28 114 40" fill="none" stroke="#FFFFFF" stroke-opacity="0.18" stroke-width="3" stroke-linecap="round"/></svg>''',
  ),
  AvatarPilihan(
    id: 'kakek',
    label: 'Kakek',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#D9E6FF"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#FFFFFF"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#BB7E53"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#BB7E53" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#BB7E53"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#BB7E53"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#CF9468"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#BDBDBD" stroke-width="3.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#BDBDBD" stroke-width="3.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#BB7E53" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M85 124 Q100 142 115 124 Z" fill="#7A2E2E"/><path d="M87 124 Q100 130 113 124 L113 125.5 Q100 131.5 87 125.5 Z" fill="#FFFFFF"/><path d="M84 119 C90 112 98 114 100 118 C102 114 110 112 116 119 C110 124 102 122 100 121 C98 122 90 124 84 119 Z" fill="#EDEDED"/><path d="M56 108 C52 80 60 70 66 70 L66 112 Z" fill="#EDEDED"/><path d="M144 108 C148 80 140 70 134 70 L134 112 Z" fill="#EDEDED"/><rect x="68" y="86" width="28" height="23" rx="6" fill="#BFE3F5" fill-opacity="0.25" stroke="#4A4A4A" stroke-width="3.4" stroke-linejoin="round"/><rect x="104" y="86" width="28" height="23" rx="6" fill="#BFE3F5" fill-opacity="0.25" stroke="#4A4A4A" stroke-width="3.4" stroke-linejoin="round"/><path d="M86 97 Q100 92 114 97" fill="none" stroke="#4A4A4A" stroke-width="3.4" stroke-linecap="round"/><path d="M68 96 L58 94 M132 96 L142 94" stroke="#4A4A4A" stroke-width="3" stroke-linecap="round"/><path d="M58 78 C58 46 76 36 100 36 C124 36 142 46 142 78 C124 70 76 70 58 78 Z" fill="#2A2A2E"/><path d="M58 78 C76 70 124 70 142 78 L141 84 C124 77 76 77 59 84 Z" fill="#000000" fill-opacity="0.13"/></svg>''',
  ),
  AvatarPilihan(
    id: 'hijab',
    label: 'Hijab',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#E0F5EC"/><path d="M46 118 C40 54 72 34 100 34 C128 34 160 54 154 118 C152 150 160 168 168 200 L32 200 C40 168 48 150 46 118 Z" fill="#2F9E8F"/><path d="M30 200 C34 170 64 156 100 156 C136 156 166 170 170 200 Z" fill="#2F9E8F"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#BB7E53"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#BB7E53"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#CF9468"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#3B2A20" stroke-width="3.4" stroke-linecap="round"/><path d="M74 93 Q82 89 90 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#3B2A20" stroke-width="3.4" stroke-linecap="round"/><path d="M110 93 Q118 89 126 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#BB7E53" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M87 126 Q100 137 113 126" fill="none" stroke="#B5524A" stroke-width="4" stroke-linecap="round"/><path d="M67 90 Q67 84 73 85 L94 88 Q98 90 96 102 Q92 111 78 109 Q67 107 67 90 Z" fill="#FFFFFF" fill-opacity="0.2" stroke="#F4F4F4" stroke-width="3.4" stroke-linejoin="round"/><path d="M103 90 Q103 84 109 85 L130 88 Q134 90 132 102 Q128 111 114 109 Q103 107 103 90 Z" fill="#FFFFFF" fill-opacity="0.2" stroke="#F4F4F4" stroke-width="3.4" stroke-linejoin="round"/><path d="M86 97 Q100 92 114 97" fill="none" stroke="#F4F4F4" stroke-width="3.4" stroke-linecap="round"/><path d="M68 96 L58 94 M132 96 L142 94" stroke="#F4F4F4" stroke-width="3" stroke-linecap="round"/><path d="M52 112 C44 52 76 36 100 36 C124 36 156 52 148 112 C146 86 130 66 100 66 C70 66 54 86 52 112 Z" fill="#2F9E8F"/><path d="M56 100 C60 80 76 68 100 68 C124 68 140 80 144 100 C134 88 118 82 100 82 C82 82 66 88 56 100 Z" fill="#2F9E8F"/><path d="M62 150 C80 162 120 162 138 150" fill="none" stroke="#FFFFFF" stroke-opacity="0.18" stroke-width="3" stroke-linecap="round"/></svg>''',
  ),
  AvatarPilihan(
    id: 'gimbal',
    label: 'Gimbal',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#FFE1E1"/><rect x="44" y="56" width="16" height="108" rx="8" fill="#2A2A2E"/><rect x="56" y="56" width="16" height="108" rx="8" fill="#2A2A2E"/><rect x="128" y="56" width="16" height="108" rx="8" fill="#2A2A2E"/><rect x="140" y="56" width="16" height="108" rx="8" fill="#2A2A2E"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#6C5CE7"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#5E3820"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#5E3820" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#5E3820"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#5E3820"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#74472B"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#2A2A2E" stroke-width="3.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#2A2A2E" stroke-width="3.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#5E3820" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M87 126 Q100 137 113 126" fill="none" stroke="#9A5A50" stroke-width="4" stroke-linecap="round"/><path d="M60 112 C58 150 78 160 100 160 C122 160 142 150 140 112 C136 128 124 130 100 130 C76 130 64 128 60 112 Z" fill="#2A2A2E"/><path d="M89 128 Q100 134 111 128" fill="none" stroke="#9A5A50" stroke-width="3.4" stroke-linecap="round"/><path d="M57 104 C52 60 76 46 100 46 C124 46 148 60 143 104 C138 86 126 74 100 74 C74 74 62 86 57 104 Z" fill="#2A2A2E"/><circle cx="82" cy="98" r="13.5" fill="#F6B26B" fill-opacity="0.45" stroke="#C0392B" stroke-width="3.4" stroke-linejoin="round"/><circle cx="118" cy="98" r="13.5" fill="#F6B26B" fill-opacity="0.45" stroke="#C0392B" stroke-width="3.4" stroke-linejoin="round"/><path d="M86 97 Q100 92 114 97" fill="none" stroke="#C0392B" stroke-width="3.4" stroke-linecap="round"/><path d="M68 96 L58 94 M132 96 L142 94" stroke="#C0392B" stroke-width="3" stroke-linecap="round"/></svg>''',
  ),
  AvatarPilihan(
    id: 'pirang',
    label: 'Pirang',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#FFF1C9"/><path d="M54 104 C50 60 74 40 100 40 C126 40 150 60 146 104 L152 168 C140 178 60 178 48 168 Z" fill="#E8C468"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#E85D9B"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#E9B79A"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#E9B79A" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#E9B79A"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#E9B79A"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#F6D5BC"/><circle cx="58" cy="124" r="4.5" fill="#FFFFFF"/><circle cx="142" cy="124" r="4.5" fill="#FFFFFF"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#E8C468" stroke-width="3.4" stroke-linecap="round"/><path d="M74 93 Q82 89 90 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#E8C468" stroke-width="3.4" stroke-linecap="round"/><path d="M110 93 Q118 89 126 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#E9B79A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M85 124 Q100 142 115 124 Z" fill="#7A2E2E"/><path d="M87 124 Q100 130 113 124 L113 125.5 Q100 131.5 87 125.5 Z" fill="#FFFFFF"/><path d="M57 104 C52 60 76 46 100 46 C124 46 148 60 143 104 C138 86 126 74 100 74 C74 74 62 86 57 104 Z" fill="#E8C468"/></svg>''',
  ),
  AvatarPilihan(
    id: 'anak',
    label: 'Anak',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#DDF3D5"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#F6C945"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#D9A57F"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#D9A57F" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#D9A57F"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#D9A57F"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#EBC09A"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><circle cx="72" cy="114" r="1.6" fill="#D9A57F"/><circle cx="78" cy="118" r="1.6" fill="#D9A57F"/><circle cx="70" cy="120" r="1.6" fill="#D9A57F"/><circle cx="122" cy="118" r="1.6" fill="#D9A57F"/><circle cx="128" cy="114" r="1.6" fill="#D9A57F"/><circle cx="130" cy="120" r="1.6" fill="#D9A57F"/><circle cx="100" cy="112" r="1.6" fill="#D9A57F"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#4B6B2A"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#5A3A28" stroke-width="3.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#4B6B2A"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#5A3A28" stroke-width="3.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#D9A57F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M85 124 Q100 142 115 124 Z" fill="#7A2E2E"/><path d="M87 124 Q100 130 113 124 L113 125.5 Q100 131.5 87 125.5 Z" fill="#FFFFFF"/><path d="M57 104 C52 60 76 46 100 46 C124 46 148 60 143 104 C138 86 126 74 100 74 C74 74 62 86 57 104 Z" fill="#5A3A28"/><path d="M58 100 C54 62 78 44 100 44 C124 44 146 62 142 100 L140 82 C124 86 76 86 60 82 Z" fill="#5A3A28"/><path d="M60 80 L140 80 L141 90 C122 94 78 94 59 90 Z" fill="#5A3A28"/></svg>''',
  ),
  AvatarPilihan(
    id: 'jambul',
    label: 'Jambul',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#E6DEFF"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#2D3A55"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#E9B79A"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#E9B79A" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#E9B79A"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#E9B79A"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#F6D5BC"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#C0562B" stroke-width="3.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#C0562B" stroke-width="3.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#E9B79A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M85 124 Q100 142 115 124 Z" fill="#7A2E2E"/><path d="M87 124 Q100 130 113 124 L113 125.5 Q100 131.5 87 125.5 Z" fill="#FFFFFF"/><path d="M56 104 C48 60 70 38 104 36 C134 34 150 56 144 104 C140 84 130 70 112 66 C96 62 70 72 56 104 Z" fill="#C0562B"/><path d="M64 62 C76 36 120 28 142 52 C124 48 92 52 64 62 Z" fill="#C0562B"/><rect x="68" y="86" width="28" height="23" rx="6" fill="#6B7A7A" fill-opacity="0.5" stroke="#58B368" stroke-width="3.4" stroke-linejoin="round"/><rect x="104" y="86" width="28" height="23" rx="6" fill="#6B7A7A" fill-opacity="0.5" stroke="#58B368" stroke-width="3.4" stroke-linejoin="round"/><path d="M86 97 Q100 92 114 97" fill="none" stroke="#58B368" stroke-width="3.4" stroke-linecap="round"/><path d="M68 96 L58 94 M132 96 L142 94" stroke="#58B368" stroke-width="3" stroke-linecap="round"/></svg>''',
  ),
  AvatarPilihan(
    id: 'bob',
    label: 'Bob',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#D8F0F7"/><path d="M52 108 C48 58 74 38 100 38 C126 38 152 58 148 108 L146 142 C130 150 70 150 54 142 Z" fill="#1E1E24"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#7BC8A4"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#E9B79A"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#E9B79A" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#E9B79A"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#E9B79A"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#F6D5BC"/><circle cx="58" cy="124" r="4.5" fill="#C0C0C8"/><circle cx="142" cy="124" r="4.5" fill="#C0C0C8"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#1E1E24" stroke-width="3.4" stroke-linecap="round"/><path d="M74 93 Q82 89 90 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#1E1E24" stroke-width="3.4" stroke-linecap="round"/><path d="M110 93 Q118 89 126 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#E9B79A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M87 126 Q100 137 113 126" fill="none" stroke="#C45A6A" stroke-width="4" stroke-linecap="round"/><path d="M57 104 C52 60 76 46 100 46 C124 46 148 60 143 104 C138 86 126 74 100 74 C74 74 62 86 57 104 Z" fill="#1E1E24"/><path d="M56 86 C70 60 130 60 144 86" fill="none" stroke="#E85D75" stroke-width="6" stroke-linecap="round"/></svg>''',
  ),
  AvatarPilihan(
    id: 'kupluk',
    label: 'Kupluk',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#FFE3D3"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#3A8FB7"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#D9A57F"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#D9A57F" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#D9A57F"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#D9A57F"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#EBC09A"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#6B3E26" stroke-width="3.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#6B3E26" stroke-width="3.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#D9A57F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M85 124 Q100 142 115 124 Z" fill="#7A2E2E"/><path d="M87 124 Q100 130 113 124 L113 125.5 Q100 131.5 87 125.5 Z" fill="#FFFFFF"/><path d="M57 104 C52 60 76 46 100 46 C124 46 148 60 143 104 C138 86 126 74 100 74 C74 74 62 86 57 104 Z" fill="#6B3E26"/><rect x="68" y="86" width="28" height="23" rx="6" fill="#FFFFFF" fill-opacity="0.15" stroke="#6B3E26" stroke-width="3.4" stroke-linejoin="round"/><rect x="104" y="86" width="28" height="23" rx="6" fill="#FFFFFF" fill-opacity="0.15" stroke="#6B3E26" stroke-width="3.4" stroke-linejoin="round"/><path d="M86 97 Q100 92 114 97" fill="none" stroke="#6B3E26" stroke-width="3.4" stroke-linecap="round"/><path d="M68 96 L58 94 M132 96 L142 94" stroke="#6B3E26" stroke-width="3" stroke-linecap="round"/><path d="M54 84 C52 44 76 32 100 32 C124 32 148 44 146 84 Z" fill="#E4572E"/><rect x="50" y="72" width="100" height="22" rx="11" fill="#E4572E"/><rect x="50" y="72" width="100" height="22" rx="11" fill="#FFFFFF" fill-opacity="0.16"/><circle cx="100" cy="30" r="8" fill="#E4572E"/></svg>''',
  ),
  AvatarPilihan(
    id: 'kepang',
    label: 'Kepang',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#FFE9F1"/><path d="M29 98 C22 128 28 156 38 168 C48 156 54 128 47 98 Z" fill="#1E1612"/><path d="M153 98 C146 128 152 156 162 168 C172 156 178 128 171 98 Z" fill="#1E1612"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#FF8FAB"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#8F532F"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#8F532F" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#8F532F"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#8F532F"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#A8683F"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#1E1612" stroke-width="3.4" stroke-linecap="round"/><path d="M74 93 Q82 89 90 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#1E1612" stroke-width="3.4" stroke-linecap="round"/><path d="M110 93 Q118 89 126 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#8F532F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M85 124 Q100 142 115 124 Z" fill="#7A2E2E"/><path d="M87 124 Q100 130 113 124 L113 125.5 Q100 131.5 87 125.5 Z" fill="#FFFFFF"/><path d="M57 104 C52 60 76 46 100 46 C124 46 148 60 143 104 C138 86 126 74 100 74 C74 74 62 86 57 104 Z" fill="#1E1612"/><path d="M56 86 C70 60 130 60 144 86" fill="none" stroke="#FFD166" stroke-width="6" stroke-linecap="round"/></svg>''',
  ),
  AvatarPilihan(
    id: 'keriting',
    label: 'Keriting',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#EAF7D7"/><circle cx="58" cy="96" r="15" fill="#1B1412"/><circle cx="54" cy="76" r="15" fill="#1B1412"/><circle cx="62" cy="58" r="15" fill="#1B1412"/><circle cx="78" cy="46" r="15" fill="#1B1412"/><circle cx="100" cy="42" r="15" fill="#1B1412"/><circle cx="122" cy="46" r="15" fill="#1B1412"/><circle cx="138" cy="58" r="15" fill="#1B1412"/><circle cx="146" cy="76" r="15" fill="#1B1412"/><circle cx="142" cy="96" r="15" fill="#1B1412"/><circle cx="70" cy="50" r="15" fill="#1B1412"/><circle cx="130" cy="50" r="15" fill="#1B1412"/><circle cx="60" cy="112" r="15" fill="#1B1412"/><circle cx="140" cy="112" r="15" fill="#1B1412"/><circle cx="88" cy="40" r="15" fill="#1B1412"/><circle cx="112" cy="40" r="15" fill="#1B1412"/><circle cx="50" cy="96" r="15" fill="#1B1412"/><circle cx="150" cy="96" r="15" fill="#1B1412"/><circle cx="56" cy="124" r="15" fill="#1B1412"/><circle cx="144" cy="124" r="15" fill="#1B1412"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#2E7D6B"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#8F532F"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#8F532F" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#8F532F"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#8F532F"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#A8683F"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#1B1412" stroke-width="3.4" stroke-linecap="round"/><path d="M74 93 Q82 89 90 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#1B1412" stroke-width="3.4" stroke-linecap="round"/><path d="M110 93 Q118 89 126 93" fill="none" stroke="#2A1D18" stroke-width="2.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#8F532F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M85 124 Q100 142 115 124 Z" fill="#7A2E2E"/><path d="M87 124 Q100 130 113 124 L113 125.5 Q100 131.5 87 125.5 Z" fill="#FFFFFF"/><path d="M62 92 C64 70 80 62 100 62 C120 62 136 70 138 92 C130 78 118 72 100 72 C82 72 70 78 62 92 Z" fill="#1B1412"/><circle cx="82" cy="98" r="13.5" fill="#FFE9B8" fill-opacity="0.4" stroke="#C9A66B" stroke-width="3.4" stroke-linejoin="round"/><circle cx="118" cy="98" r="13.5" fill="#FFE9B8" fill-opacity="0.4" stroke="#C9A66B" stroke-width="3.4" stroke-linejoin="round"/><path d="M86 97 Q100 92 114 97" fill="none" stroke="#C9A66B" stroke-width="3.4" stroke-linecap="round"/><path d="M68 96 L58 94 M132 96 L142 94" stroke="#C9A66B" stroke-width="3" stroke-linecap="round"/></svg>''',
  ),
  AvatarPilihan(
    id: 'turban',
    label: 'Turban',
    svg:
        r'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><circle cx="100" cy="100" r="100" fill="#FFF0C2"/><path d="M24 200 C28 160 62 146 100 146 C138 146 172 160 176 200 Z" fill="#355C7D"/><rect x="86" y="128" width="28" height="30" rx="10" fill="#BB7E53"/><path d="M82 148 L100 166 L118 148" fill="none" stroke="#BB7E53" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="60" cy="108" rx="8" ry="11" fill="#BB7E53"/><ellipse cx="140" cy="108" rx="8" ry="11" fill="#BB7E53"/><ellipse cx="100" cy="102" rx="41" ry="47" fill="#CF9468"/><ellipse cx="75" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="125" cy="120" rx="9" ry="6" fill="#F0817A" opacity="0.28"/><ellipse cx="82" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="82.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="83.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M73 84 Q82 80 91 84" fill="none" stroke="#2A1E18" stroke-width="3.4" stroke-linecap="round"/><ellipse cx="118" cy="98" rx="7.5" ry="8.5" fill="#FFFFFF"/><circle cx="117.5" cy="99" r="4.8" fill="#3A2A22"/><circle cx="119.6" cy="96.5" r="1.6" fill="#FFFFFF"/><path d="M109 84 Q118 80 127 84" fill="none" stroke="#2A1E18" stroke-width="3.4" stroke-linecap="round"/><path d="M97 106 Q100 114 104 108" fill="none" stroke="#BB7E53" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M87 126 Q100 137 113 126" fill="none" stroke="#B5524A" stroke-width="4" stroke-linecap="round"/><path d="M60 112 C58 150 78 160 100 160 C122 160 142 150 140 112 C136 128 124 130 100 130 C76 130 64 128 60 112 Z" fill="#2A1E18"/><path d="M89 128 Q100 134 111 128" fill="none" stroke="#B5524A" stroke-width="3.4" stroke-linecap="round"/><path d="M52 92 C46 48 72 28 100 28 C128 28 154 48 148 92 C140 76 124 66 100 66 C76 66 60 76 52 92 Z" fill="#E8A317"/><path d="M60 84 C76 52 118 40 144 70" fill="none" stroke="#000000" stroke-opacity="0.19" stroke-width="3" stroke-linecap="round"/><path d="M56 72 C80 40 122 34 146 62" fill="none" stroke="#000000" stroke-opacity="0.19" stroke-width="3" stroke-linecap="round"/><path d="M64 92 C84 62 124 54 144 82" fill="none" stroke="#000000" stroke-opacity="0.19" stroke-width="3" stroke-linecap="round"/><path d="M96 34 C106 40 112 52 108 64" fill="none" stroke="#FFFFFF" stroke-opacity="0.22" stroke-width="3" stroke-linecap="round"/></svg>''',
  ),
];

AvatarPilihan? cariAvatar(String? id) {
  if (id == null) return null;
  for (final a in daftarAvatar) {
    if (a.id == id) return a;
  }
  return null;
}

/// Lingkaran avatar. Bila [avatarId] kosong atau tidak dikenal, tampil ikon
/// orang bawaan seperti sebelumnya.
class JajanAvatar extends StatelessWidget {
  const JajanAvatar({super.key, this.avatarId, this.radius = 20});

  final String? avatarId;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final avatar = cariAvatar(avatarId);
    if (avatar == null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: JajanColors.paleBlue,
        child: Icon(
          Icons.person_outline,
          size: radius * 1.1,
          color: JajanColors.blue,
        ),
      );
    }
    return Semantics(
      label: 'Avatar ${avatar.label}',
      image: true,
      child: ExcludeSemantics(
        child: ClipOval(
          child: SvgPicture.string(
            avatar.svg,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

/// Lembar pilih avatar. Mengembalikan id avatar yang dipilih, atau null bila
/// ditutup tanpa memilih.
Future<String?> pilihAvatarSheet(
  BuildContext context, {
  String? terpilih,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih avatar',
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final a in daftarAvatar)
                  _PilihanAvatar(
                    avatar: a,
                    dipilih: a.id == terpilih,
                    onTap: () => Navigator.pop(sheetContext, a.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _PilihanAvatar extends StatelessWidget {
  const _PilihanAvatar({
    required this.avatar,
    required this.dipilih,
    required this.onTap,
  });

  final AvatarPilihan avatar;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: dipilih,
    label: avatar.label,
    child: InkWell(
      key: ValueKey('avatar_${avatar.id}'),
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: dipilih ? JajanColors.blue : Colors.transparent,
                  width: 3,
                ),
              ),
              child: JajanAvatar(avatarId: avatar.id, radius: 28),
            ),
            const SizedBox(height: 4),
            Text(
              avatar.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: dipilih ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
