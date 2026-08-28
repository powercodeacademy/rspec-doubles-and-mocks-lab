# frozen_string_literal: true

describe PaymentProcessor do
  let(:gateway) { double("PaymentProcessor Gateway") }
  let(:logger) { double("Logger") }

  let(:payment_processor) do
    PaymentProcessor.new(gateway: gateway, logger: logger)
  end

  describe "#process" do
  it "charges the account and returns the result" do
    allow(gateway).to receive(:charge)
      .with(100, "account123")
      .and_return("success")

    allow(logger).to receive(:info)

    result = payment_processor.process(100, "account123")

    expect(result).to eq("success")

    expect(gateway).to have_received(:charge)
      .with(100, "account123")
  end
end
end
