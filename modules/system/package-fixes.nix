_:

{
  nixpkgs.overlays = [
    (_final: prev: {
      nix-du = prev.nix-du.overrideAttrs { doCheck = false; };

      python314 = prev.python314.overrideAttrs (old: {
        passthru = old.passthru // {
          doc = old.passthru.doc.overrideAttrs { preBuildSphinx = "ln -s Doc/tools tools"; };
        };
      });

      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_pyFinal: pyPrev: {
          chromadb = pyPrev.chromadb.overridePythonAttrs { doCheck = false; };

          opentelemetry-instrumentation-fastapi =
            pyPrev.opentelemetry-instrumentation-fastapi.overridePythonAttrs
              (old: {
                disabledTestPaths =
                  (old.disabledTestPaths or [ ])
                  ++
                    map
                      (
                        test:
                        "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::${test}"
                      )
                      [
                        "TestFastAPIManualInstrumentation::test_sub_app_fastapi_call"
                        "TestFastAPIManualInstrumentation::test_uninstrument_app"
                        "TestFastAPIManualInstrumentation::test_uninstrument_app_after_instrument"
                        "TestFastAPIFallback::test_no_instrumentation"
                        "TestFastAPIHostHeaderURL::test_sub_app_fastapi_call"
                        "TestFastAPIHostHeaderURLNewSemconv::test_sub_app_fastapi_call"
                        "TestFastAPIHostHeaderURLBothSemconv::test_sub_app_fastapi_call"
                      ];
              });

          opentelemetry-instrumentation-sqlalchemy =
            pyPrev.opentelemetry-instrumentation-sqlalchemy.overridePythonAttrs
              (old: {
                postPatch = (old.postPatch or "") + ''
                  sed -i -E 's/sqlalchemy >= 1\.0\.0, < [0-9.]+/sqlalchemy >= 1.0.0/' src/opentelemetry/instrumentation/sqlalchemy/package.py
                '';
                pythonRelaxDeps = [ "sqlalchemy" ];
              });
        })
      ];

      ranger = prev.ranger.overrideAttrs { pname = "ranger-fm"; };
    })
  ];
}
