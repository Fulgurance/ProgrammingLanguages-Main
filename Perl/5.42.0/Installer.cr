class Target < ISM::Software
    
    def configure
        super

        if option(name: "Pass1")
            runLocalTool(name: "Configure",
                         arguments: "-des                                                               \
                                -Dprefix=/usr                                                       \
                                -Dvendorprefix=/usr                                                 \
                                -Duseshrplib                                                        \
                                -Dprivlib=/usr/lib/perl#{majorVersion}/#{version}/core_perl         \
                                -Darchlib=/usr/lib/perl#{majorVersion}/#{version}/core_perl         \
                                -Dsitelib=/usr/lib/perl#{majorVersion}/#{version}/site_perl         \
                                -Dsitearch=/usr/lib/perl#{majorVersion}/#{version}/site_perl        \
                                -Dvendorlib=/usr/lib/perl#{majorVersion}/#{version}/vendor_perl     \
                                -Dvendorarch=/usr/lib/perl#{majorVersion}/#{version}/vendor_perl    \
                                -Dman1dir=/usr/share/man/man1                                       \
                                -Dman3dir=/usr/share/man/man3                                       \
                                -Duseithreads",
                         path: inSourceBuildPath)
        else
            runLocalTool(name: "Configure",
                         arguments: "-des                                                               \
                                    -Dprefix=/usr                                                       \
                                    -Dvendorprefix=/usr                                                 \
                                    -Dprivlib=/usr/lib/perl#{majorVersion}/#{version}/core_perl         \
                                    -Darchlib=/usr/lib/perl#{majorVersion}/#{version}/core_perl         \
                                    -Dsitelib=/usr/lib/perl#{majorVersion}/#{version}/site_perl         \
                                    -Dsitearch=/usr/lib/perl#{majorVersion}/#{version}/site_perl        \
                                    -Dvendorlib=/usr/lib/perl#{majorVersion}/#{version}/vendor_perl     \
                                    -Dvendorarch=/usr/lib/perl#{majorVersion}/#{version}/vendor_perl    \
                                    -Dman1dir=/usr/share/man/man1                                       \
                                    -Dman3dir=/usr/share/man/man3                                       \
                                    -Dpager=\"/usr/bin/less -isR\"                                      \
                                    -Duseshrplib                                                        \
                                    -Duseithreads                                                       \
                                    -Dusethreads",
                         path: inSourceBuildPath,
                         environment: {"BUILD_ZLIB" => "False","BUILD_BZIP2" => "0"})
        end
    end
    
    def build
        super

        if option(name: "Pass1")
            runMakeCommand(path: inSourceBuildPath)
        else
            runMakeCommand( path:           inSourceBuildPath,
                        environment:    {"BUILD_ZLIB" => "False","BUILD_BZIP2" => "0"})
        end
    end
    
    def prepareInstallation
        super

        if option(name: "Pass1")
            runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                        path:       inSourceBuildPath)
        else
            runMakeCommand( arguments:      "DESTDIR=#{stagedPath} install",
                        path:           inSourceBuildPath,
                        environment:    {"BUILD_ZLIB" => "False","BUILD_BZIP2" => "0"})
        end
    end

end
