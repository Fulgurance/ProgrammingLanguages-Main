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
        vendor = true
        rustc = "#{sourcePath}/seed/#{target}/stage0/bin/rustc"
        cargo = "#{sourcePath}/seed/#{target}/stage0/bin/cargo"
        tools = ["cargo"]

        [install]
        prefix = "/usr"
        docdir = "share/doc/rustc-#{version}"

        [rust]
        download-rustc = false
        codegen-tests = false
        channel = "stable"
        lto = "thin"
        codegen-units = 1
        lld = false

        [target.#{target}]
        crt-static = false
        llvm-config = "#{get(variable: "LLVM_CONFIG")}"
        default-linker-linux-override = "off"
        CODE
        writeFile(path: "#{buildPath}/bootstrap.toml",data: configData)
    end

    def build
        super

        runLocalTool(name: "Bootstrap",
                     arguments: "dist --stage 2 rustc rust-std cargo",
                     path: buildPath)
    end

    def prepareInstallation
        super

        runLocalTool(name: "Bootstrap",
                     arguments: "install --stage 2 compiler/rustc library/std cargo",
                     path: buildPath,
                     environment: {"DESTDIR" => stagedPath})

        deleteMatchingFiles( path:       "#{stagedPath}",
                                            extensions: ["old"])
    end

end
