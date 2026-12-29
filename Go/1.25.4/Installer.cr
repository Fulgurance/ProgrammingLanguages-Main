class Target < ISM::Software

    def build
        super

        runLocalTool(name: "Make",
                     path: "#{inSourceBuildPath}/src",
                     environment: {   "GOARCH" => "amd64",
                                    "GOAMD64" => "v1",
                                    "GOROOT_FINAL" => "/usr/lib/go",
                                    "GOTOOLCHAIN" => "local",
                                    "GOROOT_BOOTSTRAP" => additionalSource(file: "Go-Compiler-1.25.4.tar.xz")})
    end
    
    def prepareInstallation
        super

        moveFile(   path:       "#{inSourceBuildPath}/bin",
                    newPath:    "#{stagedPath}/bin")

        moveFile(   path:       "#{inSourceBuildPath}/lib",
                    newPath:    "#{stagedPath}/lib")
    end

end
