class Target < ISM::Software
    
    def prepare
        super

        if option(name: "Clang")
            moveFile(   path: additionalSource(file: "Clang-21.1.5.tar.xz"),
                        newPath: "#{sourcePath}/tools/clang")
        end

        if option(name: "Compiler-Rt")
            moveFile(   path: additionalSource(file: "Compiler-Rt-21.1.5.tar.xz"),
                        newPath: "#{sourcePath}/projects/compiler-rt")
        end
    end
    
    def configure
        super

        runCmakeCommand(arguments:      "-DCMAKE_INSTALL_PREFIX=/usr/lib/llvm/#{majorVersion}   \
                                        -DLLVM_HOST_TRIPLE=#{triplet}         \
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
                                        -Wno-dev -G Ninja #{sourcePath}",
                        path:           buildPath,
                        environment:    {"CC" => "gcc","CXX" => "g++"})
    end

    def build
        super

        runNinjaCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        usingGlibc = component(name: "C-Library") == "Glibc"

        createDirectory(path: "#{stagedPath}/usr/bin")

        runNinjaCommand(arguments:      "install",
                        path:           buildPath,
                        environment:    {"DESTDIR" => "#{stagedPath}"})

        copyFile(   path: "#{buildPath}/bin/FileCheck",
                    targetPath: "#{stagedPath}/usr/bin/FileCheck")

        if option(name: "Clang")
            createDirectory(path: "#{stagedPath}/etc/clang")
            writeFile(path: "#{stagedPath}/etc/clang/clang.cfg",data: "-fstack-protector-strong")
            writeFile(path: "#{stagedPath}/etc/clang/clang++.cfg",data: "-fstack-protector-strong")
        end

        createDirectory(path: "#{stagedPath}/usr/bin")

        if isGreatestVersion

            if usingGlibc

                createDirectory(path: "#{stagedPath}etc/ld.so.conf.d")

                ldsoData = <<-CODE
                /usr/lib/llvm/#{majorVersion}/lib
                CODE
                writeFile(path: "#{stagedPath}etc/ld.so.conf.d/llvm.conf",data: ldsoData)
            else
                ldData = <<-CODE
                /usr/lib/llvm/#{majorVersion}/lib
                CODE
                appendToFile(path: "#{stagedPath}/etc/ld-musl-x86_64.path",data: ldData)
            end

            dirContent(path: "#{stagedPath}/usr/lib/llvm/#{majorVersion}/bin", matchHidden: true).each do |filePath|

                fileName = filePath.lchop(filePath[0..filePath.rindex("/")])

                createSymlink(   target: "/usr/lib/llvm/#{majorVersion}/bin/#{fileName}",
                            path:   "#{stagedPath}/usr/bin/#{fileName}",
                            type:   :symbolicLinkByOverwrite)

            end
        end

    end

end
