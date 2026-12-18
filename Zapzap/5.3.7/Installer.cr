class Target < ISM::Software

    def build
        super

        runPythonCommand(   arguments: "setup.py build",
                            path: buildDirectoryPath)
    end
    
    def prepareInstallation
        super

        runPythonCommand(   arguments: "setup.py install --root #{builtSoftwareDirectoryPath}#{rootPath} --install-scripts /usr/bin --single-version-externally-managed",
                            path: buildDirectoryPath)

        makeDirectory("#{builtSoftwareDirectoryPath}/#{rootPath}/usr")

        moveFile(   path:       "#{buildDirectoryPath}/share",
                    newPath:    "#{builtSoftwareDirectoryPath}/#{rootPath}/usr/share")

    end

end
