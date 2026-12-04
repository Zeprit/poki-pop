
//zelfgemaakte geluiden opruimen
for (var i = 0; i < array_length(sfxSounds); i++){ audio_free_buffer_sound(sfxSounds[i]); }
for (var i = 0; i < array_length(sfxBuffers); i++){ buffer_delete(sfxBuffers[i]); }
matrix_set(matrix_world, matrix_build_identity());
camera_destroy(view_camera[0]);
