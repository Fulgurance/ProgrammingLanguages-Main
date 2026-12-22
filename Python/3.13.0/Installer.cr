class Target < ISM::Software

    def configure
        super

        usingGlibc = component(name: "C-Library") == "Glibc"


        if option(name: "Pass1")
            runConfigureCommand(arguments:     "--prefix=/usr/lib/python/#{version} \
                                            --libdir=/usr/lib/python/#{version}/lib \
                                            --enable-shared \
                                            --without-ensurepip",
                            path:          buildPath,
                            environment:   {"LDFLAGS" => "#{linkerFlags} -Wl,-rpath,/usr/lib/python/#{version}/lib"})
        else
            runConfigureCommand(arguments:     "--prefix=/usr/lib/python/#{version} \
                                            --libdir=/usr/lib/python/#{version}/lib \
                                            --enable-shared \
                                            --without-ensurepip \
                                            --with-system-expat \
                                            #{usingGlibc ? "--enable-optimizations" : ""}",
                            path:          buildPath,
                            environment:   {"LDFLAGS" => "#{linkerFlags} -Wl,-rpath,/usr/lib/python/#{version}/lib"})
        end
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} altinstall",
                    path:       buildPath)

        createSymlink(   target: "python#{majorVersion}.#{minorVersion}",
                    path:   "#{stagedPath}usr/lib/python/#{version}/bin/python",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "python#{majorVersion}.#{minorVersion}",
                    path:   "#{stagedPath}usr/lib/python/#{version}/bin/python#{majorVersion}",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "python#{majorVersion}.#{minorVersion}-config",
                    path:   "#{stagedPath}usr/lib/python/#{version}/bin/python-config",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "python#{majorVersion}.#{minorVersion}-config",
                    path:   "#{stagedPath}usr/lib/python/#{version}/bin/python#{majorVersion}-config",
                    type:   :symbolicLinkByOverwrite)

        declareDefaultSymlink( path:   "/usr/bin/python",
                               target: "../lib/python/#{version}/bin/python#{majorVersion}.#{minorVersion}")

        declareDefaultSymlink( path:          "/usr/bin/python#{majorVersion}",
                               target:        "../lib/python/#{version}/bin/python#{majorVersion}.#{minorVersion}",
                               versionSeries: majorVersion)

        declareDefaultSymlink( path:          "/usr/bin/python#{majorVersion}.#{minorVersion}",
                               target:        "../lib/python/#{version}/bin/python#{majorVersion}.#{minorVersion}",
                               versionSeries: "#{majorVersion}.#{minorVersion}")

        declareDefaultSymlink( path:   "/usr/lib/python/default-lib",
                               target: "#{version}/lib")

        declareDefaultSymlink( path:          "/usr/lib/python/default-lib#{majorVersion}",
                               target:        "#{version}/lib",
                               versionSeries: majorVersion)
    end

end
