# spec/student/payment_processor_spec.rb

describe PaymentProcessor do
  let(:gateway) { double("PaymentProcessor Gateway") }
  let(:logger) { spy("Logger") }

  subject(:processor) do
    PaymentProcessor.new(gateway: gateway, logger: logger)
  end

  describe "#process" do
    it "returns the gateway response" do
      allow(gateway).to receive(:charge)
        .with(100, "acct-123")
        .and_return("success")

      result = processor.process(100, "acct-123")

      expect(result).to eq("success")
    end

    it "sends the charge to the gateway" do
      allow(gateway).to receive(:charge)
        .with(100, "acct-123")
        .and_return("success")

      processor.process(100, "acct-123")

      expect(gateway)
        .to have_received(:charge)
        .with(100, "acct-123")
    end
  end
end