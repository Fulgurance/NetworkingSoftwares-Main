class Target < ISM::Software
    
    def prepareInstallation
        super

        moveFile(   path:       "#{buildPath}/etc",
                    newPath:    "#{stagedPath}/etc")

        moveFile(   path:       "#{buildPath}/usr",
                    newPath:    "#{stagedPath}/usr")

        moveFile(   path:       "#{buildPath}/var",
                    newPath:    "#{stagedPath}/var")

        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workPath}/Nordvpn-Init.d",
                                                name:   "nordvpn")
        end
    end

    def showInformations
        super

        showInfo(message: "After the installation, if you wish a user able to use Nordvpn, add it in the nordvpn system group")
    end

    def deploy
        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add nordvpn default")
            end
        end
    end

end
