# Hotplugs

**Hotplugs** indicates third part helm charts of KubeCube which is used for `HotPlug`.

## How does it work?

`make pkg` replaces the local archive only when all charts package successfully.
`make images` builds locally. `make multi-arch-images IMG=...` publishes both
architectures to the selected registry. Use `make test` for an offline Helm fixture.

The init container validates the local archive or downloads it when
`DOWNLOAD_CHARTS=true` and `DOWNLOAD_URL` is supplied. The default required
packages are elasticsearch, kubecube-monitoring, logagent, logseer and thanos.
For a smaller deployment set `REQUIRED_CHARTS` to a space-separated list of the
required chart names. The logs identify the source and each package version.

Hotplugs are consists of helm charts which would be packaged as init-container for warden. 

More details please visit [hotplug](https://www.kubecube.io/docs/installation-guide/enable-plugins/).
