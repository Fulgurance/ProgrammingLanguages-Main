class Target < ISM::Software

    def configure
        super

        usingGlibc = component("C-Library").uniqueDependencyIsEnabled("@ProgrammingTools-Main:Glibc")


        if option("Pass1")
            configureSource(arguments:     "--prefix=/usr/lib/python/#{version} \
                                            --libdir=/usr/lib/python/#{version}/lib \
                                            --enable-shared \
                                            --without-ensurepip",
                            path:          buildDirectoryPath,
                            environment:   {"LDFLAGS" => "#{ENV["LDFLAGS"]?} -Wl,-rpath,/usr/lib/python/#{version}/lib"})
        else
            configureSource(arguments:     "--prefix=/usr/lib/python/#{version} \
                                            --libdir=/usr/lib/python/#{version}/lib \
                                            --enable-shared \
                                            --without-ensurepip \
                                            --with-system-expat \
                                            #{usingGlibc ? "--enable-optimizations" : ""}",
                            path:          buildDirectoryPath,
                            environment:   {"LDFLAGS" => "#{ENV["LDFLAGS"]?} -Wl,-rpath,/usr/lib/python/#{version}/lib"})
        end
    end

    def build
        super

        makeSource(path: buildDirectoryPath)
    end

    def prepareInstallation
        super

        makeSource( arguments:  "DESTDIR=#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath} altinstall",
                    path:       buildDirectoryPath)

        makeLink(   target: "python#{majorVersion}.#{minorVersion}",
                    path:   "#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}usr/lib/python/#{version}/bin/python",
                    type:   :symbolicLinkByOverwrite)

        makeLink(   target: "python#{majorVersion}.#{minorVersion}",
                    path:   "#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}usr/lib/python/#{version}/bin/python#{majorVersion}",
                    type:   :symbolicLinkByOverwrite)

        makeLink(   target: "python#{majorVersion}.#{minorVersion}-config",
                    path:   "#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}usr/lib/python/#{version}/bin/python-config",
                    type:   :symbolicLinkByOverwrite)

        makeLink(   target: "python#{majorVersion}.#{minorVersion}-config",
                    path:   "#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}usr/lib/python/#{version}/bin/python#{majorVersion}-config",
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
