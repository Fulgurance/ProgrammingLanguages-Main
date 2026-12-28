class Target < ISM::Software

    def prepare
        @buildDirectory = true
        @buildDirectoryNames["MainBuild"] = "src"
        super
    end
    
    def build
        super

        runLocalTool(name: "Make",
                     path: buildPath,
                     environment: {   "GOARCH" => "amd64",
                                    "GOAMD64" => "v1",
                                    "GOROOT_FINAL" => "/usr/lib/go",
                                    "GOTOOLCHAIN" => "local",
                                    "GOROOT_BOOTSTRAP" => "#{workspacePath}/Go-Compiler-#{version}"})
    end
    
    def prepareInstallation
        super

        moveFile(   path:       "#{sourcePath}/bin",
                    newPath:    "#{stagedPath}/bin")

        moveFile(   path:       "#{sourcePath}/lib",
                    newPath:    "#{stagedPath}/lib")
    end

end
