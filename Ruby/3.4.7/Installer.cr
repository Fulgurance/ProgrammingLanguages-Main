class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --disable-rpath         \
                                 --enable-shared         \
                                 --without-valgrind      \
                                 --without-baseruby      \
                                    ac_cv_func_qsort_r=no   \
                                 --disable-install-doc   \
                                 --disable-install-rdoc  \
                                 --disable-install-capi",
                     path: inSourceBuildPath)
    end
    
    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
