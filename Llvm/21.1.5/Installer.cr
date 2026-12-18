class Target < ISM::Software
    
    def prepare
        @buildDirectory = true
        super

        if option("Clang")
            moveFile(   "#{workDirectoryPath}/Clang",
                        "#{mainWorkDirectoryPath}/tools/clang")
        end

        if option("Compiler-Rt")
            moveFile(   "#{workDirectoryPath}/Compiler-Rt",
                        "#{mainWorkDirectoryPath}/projects/compiler-rt")
        end
    end
    
    def configure
        super

        runCmakeCommand(arguments:      "-DCMAKE_INSTALL_PREFIX=/usr/lib/llvm/#{majorVersion}   \
                                        -DLLVM_HOST_TRIPLE=#{systemTarget}         \
                                        -DLLVM_ENABLE_FFI=ON                                    \
                                        -DCMAKE_BUILD_TYPE=Release                              \
                                        -DLLVM_BUILD_LLVM_DYLIB=ON                              \
                                        -DLLVM_LINK_LLVM_DYLIB=ON                               \
                                        -DLLVM_ENABLE_RTTI=ON                                   \
                                        -DLLVM_TARGETS_TO_BUILD=\"host;BPF\"                    \
                                        -DLLVM_BINUTILS_INCDIR=/usr/include                     \
                                        -DLLVM_INCLUDE_BENCHMARKS=OFF                           \
                                        -DCLANG_DEFAULT_PIE_ON_LINUX=ON                         \
                                        -DCLANG_CONFIG_FILE_SYSTEM_DIR=/etc/clang               \
                                        -Wno-dev -G Ninja ..",
                        path:           buildDirectoryPath,
                        environment:    {"CC" => "gcc","CXX" => "g++"})
    end

    def build
        super

        runNinjaCommand(path: buildDirectoryPath)
    end
    
    def prepareInstallation
        super

        usingGlibc = component("C-Library").uniqueDependencyIsEnabled("@ProgrammingTools-Main:Glibc")

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin")

        runNinjaCommand(arguments:      "install",
                        path:           buildDirectoryPath,
                        environment:    {"DESTDIR" => "#{builtSoftwareDirectoryPath}#{rootPath}"})

        copyFile(   "#{buildDirectoryPath}/bin/FileCheck",
                    "#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/FileCheck")

        if option("Clang")
            makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/etc/clang")
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}/etc/clang/clang.cfg","-fstack-protector-strong")
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}/etc/clang/clang++.cfg","-fstack-protector-strong")
        end

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin")

        if isGreatestVersion

            if usingGlibc

                makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}etc/ld.so.conf.d")

                ldsoData = <<-CODE
                /usr/lib/llvm/#{majorVersion}/lib
                CODE
                fileWriteData("#{builtSoftwareDirectoryPath}/#{rootPath}etc/ld.so.conf.d/llvm.conf",ldsoData)
            else
                ldData = <<-CODE
                /usr/lib/llvm/#{majorVersion}/lib
                CODE
                fileAppendData("#{builtSoftwareDirectoryPath}/#{rootPath}/etc/ld-musl-x86_64.path",ldData)
            end

            directoryContent("#{builtSoftwareDirectoryPath}#{rootPath}/usr/lib/llvm/#{majorVersion}/bin", matchHidden: true).each do |filePath|

                fileName = filePath.lchop(filePath[0..filePath.rindex("/")])

                makeLink(   target: "/usr/lib/llvm/#{majorVersion}/bin/#{fileName}",
                            path:   "#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/#{fileName}",
                            type:   :symbolicLinkByOverwrite)

            end
        end

    end

end
