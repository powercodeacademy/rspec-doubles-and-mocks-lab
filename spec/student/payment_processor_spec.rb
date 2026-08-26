# frozen_string_literal: true

describe PaymentProcessor do
  let(:gateway) { double('PaymentProcessor gateway') }
  let(:logger) { double('PaymentProcessor logger') }
  let(:processor) { PaymentProcessor.new(gateway: gateway, logger: logger) }

  describe "#process" do
    it "returns the result of charging the gateway" do
      allow(gateway).to receive(:charge).with(100, 'acct_1').and_return('charged')
      allow(logger).to receive(:info)

      result = processor.process(100, 'acct_1')

      expect(result).to eq('charged')
    end

    it "calls charge on the gateway with the correct arguments" do
      allow(gateway).to receive(:charge).and_return('charged')
      allow(logger).to receive(:info)

      processor.process(100, 'acct_1')

      expect(gateway).to have_received(:charge).with(100, 'acct_1')
    end

    it "logs an info message after a successful charge" do
      allow(gateway).to receive(:charge).and_return('charged')
      allow(logger).to receive(:info)

      processor.process(100, 'acct_1')

      expect(logger).to have_received(:info).with('Charged 100 to acct_1')
    end

    it "logs an error and re-raises when the gateway raises an error" do
      allow(gateway).to receive(:charge).and_raise(StandardError, 'gateway down')
      allow(logger).to receive(:error)

      expect { processor.process(100, 'acct_1') }.to raise_error(StandardError, 'gateway down')
      expect(logger).to have_received(:error).with('gateway down')
    end

    it "raises an ArgumentError and never calls the gateway for a non-positive amount" do
      allow(gateway).to receive(:charge)
      allow(logger).to receive(:error)

      expect { processor.process(0, 'acct_1') }.to raise_error(ArgumentError, 'Amount must be positive')
      expect(gateway).not_to have_received(:charge)
    end
  end

  describe "#refund" do
    it "returns the result of refunding via the gateway" do
      allow(gateway).to receive(:refund).with(50, 'acct_1').and_return('refunded')
      allow(logger).to receive(:info)

      result = processor.refund(50, 'acct_1')

      expect(result).to eq('refunded')
    end

    it "calls refund on the gateway with the correct arguments" do
      allow(gateway).to receive(:refund).and_return('refunded')
      allow(logger).to receive(:info)

      processor.refund(50, 'acct_1')

      expect(gateway).to have_received(:refund).with(50, 'acct_1')
    end
  end
end