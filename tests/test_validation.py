import pandas as pd

from credrisk.validation import validate_application_frame


def valid_frame() -> pd.DataFrame:
    return pd.DataFrame({
        "SK_ID_CURR": [100001, 100002],
        "TARGET": [0, 1],
        "CODE_GENDER": ["M", "F"],
        "NAME_EDUCATION_TYPE": ["Higher education", "Secondary / secondary special"],
        "NAME_INCOME_TYPE": ["Working", "Working"],
        "NAME_FAMILY_STATUS": ["Married", "Single / not married"],
        "NAME_HOUSING_TYPE": ["House / apartment", "Rented apartment"],
        "OCCUPATION_TYPE": ["Laborers", "Sales staff"],
        "FLAG_OWN_CAR": ["Y", "N"],
        "FLAG_OWN_REALTY": ["Y", "N"],
        "AMT_INCOME_TOTAL": [150000.0, 90000.0],
        "AMT_CREDIT": [500000.0, 250000.0],
        "AMT_ANNUITY": [25000.0, 15000.0],
        "DAYS_BIRTH": [-12000, -16000],
        "DAYS_EMPLOYED": [-1000, -2000],
    })


def test_valid_application_frame_passes():
    assert validate_application_frame(valid_frame()) == []


def test_duplicate_applicant_fails():
    frame = valid_frame()
    frame.loc[1, "SK_ID_CURR"] = frame.loc[0, "SK_ID_CURR"]
    assert "SK_ID_CURR is not unique in application_train" in validate_application_frame(frame)


def test_invalid_target_fails():
    frame = valid_frame()
    frame.loc[0, "TARGET"] = 2
    assert any("TARGET" in error for error in validate_application_frame(frame))
