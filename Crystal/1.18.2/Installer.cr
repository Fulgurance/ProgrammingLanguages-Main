class Target < ISM::Software
    
    def build
        super

        runMakeCommand( path:           buildPath,
                    environment:    {   "CRYSTAL" => "#{workPath}/Crystal-Compiler-#{version}/bin/crystal"})
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "PREFIX=/usr DESTDIR=#{stagedPath} install",
                    path:       buildPath,
                    environment:    {   "CRYSTAL" => "#{workPath}/Crystal-Compiler-#{version}/bin/crystal"})
    end

end
