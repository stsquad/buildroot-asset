This project is a buildroot asset wrapper. The intention is to
checkout a buildroot tree submodule and build the assets, copy them
out of the build tree, clean up and the build tree and then prepare
them to be published as build assets via github actions. The asset
should contain the images as well as enough metadata (.config and HEAD
reference) for a user to rebuild by hand if they want.

