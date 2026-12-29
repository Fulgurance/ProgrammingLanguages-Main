class Target < ISM::Software
    
    def build
        super

        runMakeCommand( path:           inSourceBuildPath,
                    environment:    {   "CRYSTAL" => "#{additionalSource(file: "Crystal-Compiler-1.14.0.tar.xz")}/bin/crystal"})
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "PREFIX=/usr DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath,
                    environment:    {   "CRYSTAL" => "#{additionalSource(file: "Crystal-Compiler-1.14.0.tar.xz")}/bin/crystal"})
    end

end
