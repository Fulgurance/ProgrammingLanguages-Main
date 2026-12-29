class Target < ISM::Software
    
    def build
        super

        runMakeCommand( path:           inSourceBuildPath,
                    environment:    {   "CRYSTAL" => "#{additionalSource(file: "Crystal-Compiler-1.22.3.tar.xz")}/bin/crystal"})
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "PREFIX=/usr DESTDIR=#{stagedPath} install_compiler install_completions",
                    path:       inSourceBuildPath,
                    environment:    {   "CRYSTAL" => "#{additionalSource(file: "Crystal-Compiler-1.22.3.tar.xz")}/bin/crystal"})
    end

end
