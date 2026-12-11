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

        declareDefaultSymlink( path:   "/usr/bin/python",
                               target: "../lib/python/#{version}/bin/python#{majorVersion}.#{minorVersion}")

        declareDefaultSymlink( path:          "/usr/bin/python#{majorVersion}",
                               target:        "../lib/python/#{version}/bin/python#{majorVersion}.#{minorVersion}",
                               versionSeries: majorVersion)
    end

end
