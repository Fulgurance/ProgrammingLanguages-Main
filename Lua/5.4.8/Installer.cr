class Target < ISM::Software
    
    def prepare
        super

        luaData = <<-CODE
        V=5.4
        R=5.4.8

        prefix=/usr
        INSTALL_BIN=${prefix}/bin
        INSTALL_INC=${prefix}/include
        INSTALL_LIB=${prefix}/lib
        INSTALL_MAN=${prefix}/share/man/man1
        INSTALL_LMOD=${prefix}/share/lua/${V}
        INSTALL_CMOD=${prefix}/lib/lua/${V}
        exec_prefix=${prefix}
        libdir=${exec_prefix}/lib
        includedir=${prefix}/include

        Name: Lua
        Description: An Extensible Extension Language
        Version: ${R}
        Requires:
        Libs: -L${libdir} -llua -lm -ldl
        Cflags: -I${includedir}
        CODE
        writeFile(path: "#{sourcePath}/lua.pc",data: luaData)
    end
    
    def build
        super

        runMakeCommand( arguments: "linux",
                    path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} \
                                INSTALL_TOP=#{stagedPath}/usr \
                                INSTALL_DATA=\"cp -d\" \
                                INSTALL_MAN=#{stagedPath}/usr/share/man/man1 \
                                TO_LIB=\"liblua.so liblua.so.5.4 liblua.so.5.4.8\" \
                                install",
                    path:       inSourceBuildPath)

        createDirectory(path: "#{stagedPath}/usr/lib/pkgconfig")

        copyFile(   path: "#{inSourceBuildPath}/lua.pc",
                    targetPath: "#{stagedPath}/usr/lib/pkgconfig/lua.pc")
    end

end
