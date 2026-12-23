class Target < ISM::Software

    def prepare
        @buildDirectory = true
        @buildDirectoryNames["MainBuild"] = "obj"
        super

    end
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --with-intl-api         \
                                 --with-system-zlib      \
                                 --with-system-icu       \
                                 --disable-jemalloc      \
                                 --disable-debug-symbols \
                                 --enable-readline",
                     path: buildPath)
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

    def install
        super

    end

end
