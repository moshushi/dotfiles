local M = {}

M.cpu_env = table.concat({
    "env",
    "LIBGL_ALWAYS_SOFTWARE=1",
    "__GLX_VENDOR_LIBRARY_NAME=mesa",
    "__EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json",
    "MESA_LOADER_DRIVER_OVERRIDE=llvmpipe",
    "GALLIUM_DRIVER=llvmpipe",
    "GBM_BACKEND=null",
    "VK_DRIVER_FILES=/dev/null",
    "VK_ICD_FILENAMES=/dev/null",
    "QT_QUICK_BACKEND=software",
    "QT_OPENGL=software"
}, " ") .. " "

return M
