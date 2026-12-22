class Target < ISM::Software

    def prepare
        super

        mozconfigData = <<-CODE
        ac_add_options #{option(name: "Wireless-Tools") ? "--enable-necko-wifi" : "--disable-necko-wifi"}
        ac_add_options --enable-pulseaudio
        ac_add_options --disable-alsa
        ac_add_options --with-system-libevent
        ac_add_options --with-system-libvpx
        ac_add_options --with-system-nspr
        ac_add_options --with-system-nss
        ac_add_options #{option(name: "Elf-Hack") ? "--enable-elf-hack" : "--disable-elf-hack"}
        ac_add_options --prefix=/usr
        ac_add_options --enable-application=comm/mail
        ac_add_options --disable-crashreporter
        ac_add_options --disable-updater
        ac_add_options --disable-debug
        ac_add_options --disable-debug-symbols
        ac_add_options --disable-tests
        ac_add_options --enable-optimize=-O2
        ac_add_options --enable-linker=gold
        ac_add_options --enable-official-branding
        ac_add_options --enable-system-ffi
        ac_add_options --enable-system-pixman
        ac_add_options --with-system-jpeg
        ac_add_options --with-system-png
        ac_add_options --with-system-zlib
        ac_add_options --without-wasm-sandboxed-libraries
        CODE
        writeFile(path: "#{buildPath}/mozconfig",data: mozconfigData)
    end
    
    def configure
        super

        runPythonCommand(   arguments:      "./mach configure",
                            path:           buildPath,
                            environment:    {   "CC" => "#{get(variable: "LLVM_DIR")}/bin/clang",
                                                "CXX" => "#{get(variable: "LLVM_DIR")}/bin/clang++",
                                                "CLANG_PATH" => "#{get(variable: "LLVM_DIR")}/bin/clang",
                                                "LIBCLANG_PATH" => "#{get(variable: "LLVM_DIR")}/lib",
                                                "MACH_BUILD_PYTHON_NATIVE_PACKAGE_SOURCE" => "none",
                                                "MOZBUILD_STATE_PATH" => "mozbuild"})
    end

    def build
        super

        runPythonCommand(   arguments:      "./mach build",
                            path:           buildPath,
                            environment:    {   "MACH_BUILD_PYTHON_NATIVE_PACKAGE_SOURCE" => "none",
                                                "MOZBUILD_STATE_PATH" => "mozbuild"})
    end
    
    def prepareInstallation
        super

        runPythonCommand(   arguments:      "./mach install",
                            path:           buildPath,
                            environment:    {   "MACH_BUILD_PYTHON_NATIVE_PACKAGE_SOURCE" => "none",
                                                "DESTDIR" => "#{stagedPath}"})

        createDirectory(path: "#{stagedPath}usr/share/applications")

        thunderbirdData = <<-CODE
        [Desktop Entry]
        Name=Thunderbird Mail
        Comment=Send and receive mail with Thunderbird
        GenericName=Mail Client
        Exec=thunderbird %u
        Terminal=false
        Type=Application
        Icon=thunderbird
        Categories=Network;Email;
        MimeType=text/html;text/xml;application/xhtml+xml;application/xml;application/rss+xml;x-scheme-handler/mailto;
        StartupNotify=true
        CODE
        writeFile(path: "#{stagedPath}usr/share/applications/thunderbird.desktop",data: thunderbirdData)

        createDirectory(path: "#{stagedPath}usr/share/pixmaps")

        createSymlink(   target: "/usr/lib/thunderbird/chrome/icons/default/default256.png",
                    path:   "#{stagedPath}/usr/share/pixmaps/thunderbird.png",
                    type:   :symbolicLinkByOverwrite)
    end

end
