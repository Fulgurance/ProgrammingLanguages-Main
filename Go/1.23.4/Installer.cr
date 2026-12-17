class Target < ISM::Software

    def prepare
        @buildDirectory = true
        @buildDirectoryNames["MainBuild"] = "src"
        super
    end
    
    def build
        super

        runFile(file:       "make.bash",
                path:       buildDirectoryPath,
                environment:    {   "GOARCH" => "amd64",
                                    "GOAMD64" => "v1",
                                    "GOROOT_FINAL" => "/usr/lib/go",
                                    "GOTOOLCHAIN" => "local",
                                    "GOROOT_BOOTSTRAP" => "#{workDirectoryPath}/Go-Compiler-#{version}"})
    end
    
    def prepareInstallation
        super

        moveFile(   path:       "#{mainWorkDirectoryPath}/bin",
                    newPath:    "#{builtSoftwareDirectoryPath}/#{Ism.settings.rootPath}/bin")

        moveFile(   path:       "#{mainWorkDirectoryPath}/lib",
                    newPath:    "#{builtSoftwareDirectoryPath}/#{Ism.settings.rootPath}/lib")
    end

end
