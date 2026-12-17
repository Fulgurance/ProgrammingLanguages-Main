class Target < ISM::Software
    
    def build
        super

        makeSource( path:           buildDirectoryPath,
                    environment:    {   "CRYSTAL" => "#{workDirectoryPath}/Crystal-Compiler-#{version}/bin/crystal"})
    end
    
    def prepareInstallation
        super

        makeSource( arguments:  "PREFIX=/usr DESTDIR=#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath} install_compiler install_completions",
                    path:       buildDirectoryPath,
                    environment:    {   "CRYSTAL" => "#{workDirectoryPath}/Crystal-Compiler-#{version}/bin/crystal"})
    end

end
