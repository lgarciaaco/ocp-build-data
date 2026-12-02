# ART-22738: transport image that carries the opm tarballs under /releases/ for the Konflux
# push-artifacts-to-cdn pipeline. The binaries are copied unchanged from the release's
# operator-framework-tools images (/tools/, the files promote.py extract_opm publishes on
# mirror.openshift.com). Nothing is compiled or injected. Only the native packer stage runs commands.
# Doozer rewrites every FROM at rebase time from from.builder (per-arch digests of
# ose-operator-framework-tools) and from.stream (rhel9). The literal digests below are the 4.22.24
# images, only for local validation builds.
# RELEASE_VERSION and DIGEST_* are written as ARG defaults by the binaries-cdn-release rebase. opm does
# not use them, but the job checks them against the release payloads (verify_release_values).

FROM --platform=linux/amd64 quay.io/openshift-release-dev/ocp-v4.0-art-dev@sha256:18cc8de46c56354f77ebf17914235fc792fc65aadbecc191981e135e377007be AS ofw_amd64
FROM --platform=linux/arm64 quay.io/openshift-release-dev/ocp-v4.0-art-dev@sha256:2de12b6bf73dd250f5f5e15847c6249716bb1e5aa5f9012c4ab0180929d720b1 AS ofw_arm64
FROM --platform=linux/ppc64le quay.io/openshift-release-dev/ocp-v4.0-art-dev@sha256:51a5ce7675c115b30cb4919a07b96e54d41f51b98ee4abec13879fb3e06e5ac7 AS ofw_ppc64le
FROM --platform=linux/s390x quay.io/openshift-release-dev/ocp-v4.0-art-dev@sha256:ac27994aee7ac1d88589f5abd4a3905c9ac8c0dddc48b951c3aba5d7c2f1a899 AS ofw_s390x

FROM ofw_amd64 AS packer
USER 0
COPY --from=ofw_amd64 /tools/opm-rhel8 /tools/opm-rhel9 /tools/darwin-amd64-opm /tools/windows-amd64-opm /in/amd64/
COPY --from=ofw_arm64 /tools/opm-rhel8 /tools/opm-rhel9 /in/arm64/
COPY --from=ofw_ppc64le /tools/opm-rhel8 /tools/opm-rhel9 /in/ppc64le/
COPY --from=ofw_s390x /tools/opm-rhel8 /tools/opm-rhel9 /in/s390x/
COPY package.sh /work/
ARG RELEASE_VERSION
ARG DIGEST_X86_64
ARG DIGEST_AARCH64
ARG DIGEST_PPC64LE
ARG DIGEST_S390X
ARG DIGEST_MULTI
ARG EXPECTED_TARBALLS=10
RUN bash /work/package.sh

FROM registry.access.redhat.com/ubi9/ubi-minimal:latest
COPY --from=packer /releases/ /releases/
ENTRYPOINT ["sh", "-c", "echo 'opm binaries container; not runnable' && exit 1"]
CMD []
LABEL summary="OpenShift opm binaries container" \
      description="Transport image carrying the opm binaries tarballs under /releases for the CDN. Not a runtime image." \
      io.k8s.display-name="OpenShift opm binaries container" \
      io.k8s.description="Transport image carrying the opm binaries tarballs under /releases for the CDN. Not a runtime image." \
      io.openshift.tags="openshift,opm,binaries"
