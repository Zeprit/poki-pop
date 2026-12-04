
//het grote plaatje glad verkleind op het scherm zetten (supersampling)
matrix_set(matrix_world, matrix_build_identity());
gpu_set_blendenable(false);
gpu_set_texfilter(true);
draw_surface_stretched(application_surface, 0, 0, window_get_width(), window_get_height());
gpu_set_blendenable(true);
