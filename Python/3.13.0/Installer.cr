class Target < ISM::Software
    
    def configure
        super

        usingGlibc = component("C-Library").uniqueDependencyIsEnabled("@ProgrammingTools-Main:Glibc")

        if option("Pass1")
            configureSource(arguments:  "--prefix=/usr  \
                                        --enable-shared \
                                        --without-ensurepip",
                            path:       buildDirectoryPath)
        else
            configureSource(arguments:  "--prefix=/usr                          \
                                        --enable-shared                         \
                                        --with-system-expat                     \
                                        #{usingGlibc ? "--enable-optimizations" : ""}",
                            path:       buildDirectoryPath)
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

        if isGreatestVersion
            makeLink(   target: "python#{majorVersion}",
                        path:   "#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}usr/bin/python#{majorVersion}.#{minorVersion}",
                        type:   :symbolicLinkByOverwrite)

            makeLink(   target: "python",
                        path:   "#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}usr/bin/python#{majorVersion}",
                        type:   :symbolicLinkByOverwrite)

            makeDirectory("#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}etc/profile.d")

            pythonData = <<-CODE
            pathappend /usr/lib/python#{majorVersion}.#{minorVersion}/site-packages PYTHONPATH
            CODE
            fileWriteData("#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}etc/profile.d/python.sh",pythonData)
        else
            deleteFile("#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}usr/bin/python#{majorVersion}")
        end
    end

end
