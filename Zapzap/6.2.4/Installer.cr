class Target < ISM::Software

    def build
        super

        runPythonCommand(   arguments: "setup.py build",
                            path: buildPath)
    end
    
    def prepareInstallation
        super

        runPythonCommand(   arguments: "setup.py install --root #{stagedPath} --install-scripts /usr/bin --single-version-externally-managed",
                            path: buildPath)

        createDirectory(path: "#{stagedPath}/usr")

        moveFile(   path:       "#{buildPath}/share",
                    newPath:    "#{stagedPath}/usr/share")

    end

end
