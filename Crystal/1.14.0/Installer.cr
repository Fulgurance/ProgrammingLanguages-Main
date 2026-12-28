class Target < ISM::Software
    
    def build
        super

        runMakeCommand( path:           buildPath,
                    environment:    {   "CRYSTAL" => "#{workspacePath}/Crystal-Compiler-#{version}/bin/crystal"})
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "PREFIX=/usr DESTDIR=#{stagedPath} install",
                    path:       buildPath,
                    environment:    {   "CRYSTAL" => "#{workspacePath}/Crystal-Compiler-#{version}/bin/crystal"})
    end

end
