class Target < ISM::Software

    def configure
        super

        usingGlibc = component(name: "C-Library") == "Glibc"


        if option(name: "Pass1")
            runLocalTool(name: "Configure",
                         arguments: "--prefix=/usr/lib/python/#{version} \
                                     --libdir=/usr/lib/python/#{version}/lib \
                                     --enable-shared \
                                     --without-ensurepip",
                         path: inSourceBuildPath,
                         environment: {"LDFLAGS" => "#{linkerFlags} -Wl,-rpath,/usr/lib/python/#{version}/lib"})
        else
            runLocalTool(name: "Configure",
                         arguments: "--prefix=/usr/lib/python/#{version} \
                                     --libdir=/usr/lib/python/#{version}/lib \
                                     --enable-shared \
                                     --without-ensurepip \
                                     --with-system-expat \
                                     #{usingGlibc ? "--enable-optimizations" : ""}",
                         path: inSourceBuildPath,
                         environment: {"LDFLAGS" => "#{linkerFlags} -Wl,-rpath,/usr/lib/python/#{version}/lib"})
        end
    end

    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} altinstall",
                    path:       inSourceBuildPath)

        createSymlink(   target: "python#{versionFamily}",
                    path:   "#{stagedPath}usr/lib/python/#{version}/bin/python",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "python#{versionFamily}",
                    path:   "#{stagedPath}usr/lib/python/#{version}/bin/python#{majorVersion}",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "python#{versionFamily}-config",
                    path:   "#{stagedPath}usr/lib/python/#{version}/bin/python-config",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "python#{versionFamily}-config",
                    path:   "#{stagedPath}usr/lib/python/#{version}/bin/python#{majorVersion}-config",
                    type:   :symbolicLinkByOverwrite)

        declareDefaultSymlink( path:   "/usr/bin/python",
                               target: "../lib/python/#{version}/bin/python#{versionFamily}")

        declareDefaultSymlink( path:          "/usr/bin/python#{majorVersion}",
                               target:        "../lib/python/#{version}/bin/python#{versionFamily}",
                               versionSeries: majorVersion)

        declareDefaultSymlink( path:          "/usr/bin/python#{versionFamily}",
                               target:        "../lib/python/#{version}/bin/python#{versionFamily}",
                               versionSeries: "#{versionFamily}")

        declareDefaultSymlink( path:   "/usr/lib/python/default-lib",
                               target: "#{version}/lib")

        declareDefaultSymlink( path:          "/usr/lib/python/default-lib#{majorVersion}",
                               target:        "#{version}/lib",
                               versionSeries: majorVersion)
    end

end
