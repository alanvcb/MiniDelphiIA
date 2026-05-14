program ProjIA1;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Math;

type
  TMiniAIModel = class
  private
    FWeightPain: Double;
    FWeightFever: Double;
    FWeightFine: Double;
    FBias: Double;

    function Sigmoid(X: Double): Double;
    function ContainsWord(const Text, Word: string): Boolean;
    procedure ExtractFeatures(
      const Text: string;
      out Pain, Fever, Fine: Double
    );
  public
    constructor Create;

    function Predict(const Text: string): Double;
    procedure Analyze(const Text: string);
  end;

constructor TMiniAIModel.Create;
begin
  // Fixed weights.
  // Positive weights increase the "concerning" score.
  // Negative weights decrease it.
  FWeightPain  := 2.0;
  FWeightFever := 2.5;
  FWeightFine  := -3.0;

  // Bias shifts the final result.
  FBias := -1.0;
end;

function TMiniAIModel.Sigmoid(X: Double): Double;
begin
  Result := 1 / (1 + Exp(-X));
end;

function TMiniAIModel.ContainsWord(const Text, Word: string): Boolean;
begin
  Result := Pos(LowerCase(Word), LowerCase(Text)) > 0;
end;

procedure TMiniAIModel.ExtractFeatures(
  const Text: string;
  out Pain, Fever, Fine: Double
);
begin
  if ContainsWord(Text, 'pain') then
    Pain := 1
  else
    Pain := 0;

  if ContainsWord(Text, 'fever') then
    Fever := 1
  else
    Fever := 0;

  if ContainsWord(Text, 'fine') then
    Fine := 1
  else
    Fine := 0;
end;

function TMiniAIModel.Predict(const Text: string): Double;
var
  Pain: Double;
  Fever: Double;
  Fine: Double;
  Sum: Double;
begin
  ExtractFeatures(Text, Pain, Fever, Fine);

  Sum :=
    (Pain  * FWeightPain) +
    (Fever * FWeightFever) +
    (Fine  * FWeightFine) +
    FBias;

  Result := Sigmoid(Sum);
end;

procedure TMiniAIModel.Analyze(const Text: string);
var
  Probability: Double;
begin
  Probability := Predict(Text);

  Writeln('Text: ', Text);
  Writeln(
    'Probability of being concerning: ',
    FormatFloat('0.0000', Probability)
  );

  if Probability >= 0.5 then
    Writeln('Classification: CONCERNING')
  else
    Writeln('Classification: NOT CONCERNING');

  Writeln(StringOfChar('-', 60));
end;

var
  Model: TMiniAIModel;

begin
  Model := TMiniAIModel.Create;
  try
    Model.Analyze('I have pain and fever');
    Model.Analyze('I feel fine');
    Model.Analyze('I have pain but I feel fine');
    Model.Analyze('I have fever');
    Model.Analyze('Everything is fine');
  finally
    Model.Free;
  end;

  Writeln('Press ENTER to finish.');
  Readln;
end.
