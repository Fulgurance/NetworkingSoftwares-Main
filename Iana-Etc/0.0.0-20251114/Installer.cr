class Target < ISM::Software
    
    def prepareInstallation
        super

        makeDirectory("#{builtSoftwareDirectoryPath}/#{rootPath}/etc")

        moveFile(   "#{mainWorkDirectoryPath}/services",
                    "#{builtSoftwareDirectoryPath}/#{rootPath}/etc/services")

        moveFile(   "#{mainWorkDirectoryPath}/protocols",
                    "#{builtSoftwareDirectoryPath}/#{rootPath}/etc/protocols")

    end

end
