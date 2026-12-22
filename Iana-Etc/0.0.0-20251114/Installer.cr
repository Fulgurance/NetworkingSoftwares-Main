class Target < ISM::Software
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}/etc")

        moveFile(   path: "#{sourcePath}/services",
                    newPath: "#{stagedPath}/etc/services")

        moveFile(   path: "#{sourcePath}/protocols",
                    newPath: "#{stagedPath}/etc/protocols")

    end

end
