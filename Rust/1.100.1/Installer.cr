class Target < ISM::Software

    def prepare
        super

        architecture = systemTargetArchitecture
        os = systemTargetOs
        abi = systemTargetAbi
        target = "#{architecture}-unknown-#{os}-#{abi}"

        configData = <<-CODE
        change-id = "ignore"

        [llvm]
        download-ci-llvm = false
        link-shared = true

        [build]
        build = "#{target}"
        target = ["#{target}"]
        docs = false
        extended = true
        locked-deps = true
        tools = ["cargo", "rustdoc"]

        [install]
        prefix = "/usr"
        docdir = "share/doc/rustc-#{@information.version}"

        [rust]
        channel = "stable"
        lto = "thin"
        codegen-units = 1
        lld = false

        [target.#{target}]
        crt-static = false
        llvm-config = "#{use(variable: "LLVM_CONFIG")}"
        default-linker-linux-override = "off"
        CODE
        fileWriteData("#{buildDirectoryPath}/config.toml",configData)
    end

    def build
        super

        runPythonCommand(   arguments:      "./x.py build library/std",
                            path:           buildDirectoryPath,
                            environment:    {   "LIBSSH2_SYS_USE_PKG_CONFIG" => "1",
                                                "LIBSQLITE3_SYS_USE_PKG_CONFIG" => "1"})
    end

    def prepareInstallation
        super

        runPythonCommand(   arguments:      "./x.py install rustc std cargo",
                            path:           buildDirectoryPath,
                            environment:    {   "DESTDIR" => "#{builtSoftwareDirectoryPath}#{rootPath}",
                                                "LIBSSH2_SYS_USE_PKG_CONFIG" => "1",
                                                "LIBSQLITE3_SYS_USE_PKG_CONFIG" => "1"})

        deleteAllFilesRecursivelyFinishing( path:       "#{builtSoftwareDirectoryPath}#{rootPath}",
                                            extensions: ["old"])
    end

end
