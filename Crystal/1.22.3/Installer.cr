class Target < ISM::Software
    
    def build
        super

        makeSource( path:           buildDirectoryPath,
                    environment:    {   "PATH" => "#{workDirectoryPath}/Crystal-Compiler-#{version}/bin:${LLVM_DIR}/bin:$PATH"})
    end
    
    def prepareInstallation
        super

        makeSource( arguments:  "PREFIX=/usr DESTDIR=#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath} install_compiler install_completions",
                    path:       buildDirectoryPath,
                    environment:    {   "PATH" => "#{workDirectoryPath}/Crystal-Compiler-#{version}/bin:${LLVM_DIR}/bin:$PATH"})
    end

end
